package com.simon.examplus.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.simon.examplus.common.ResultCode;
import com.simon.examplus.dto.paper.GeneticPaperRequest;
import com.simon.examplus.dto.paper.PaperCreateRequest;
import com.simon.examplus.dto.paper.PaperQualityReport;
import com.simon.examplus.dto.paper.ReplaceQuestionRequest;
import com.simon.examplus.entity.ExamPaper;
import com.simon.examplus.entity.PaperQuestion;
import com.simon.examplus.entity.Question;
import com.simon.examplus.exception.BusinessException;
import com.simon.examplus.mapper.ExamPaperMapper;
import com.simon.examplus.mapper.PaperQuestionMapper;
import com.simon.examplus.mapper.QuestionMapper;
import com.simon.examplus.mapper.SysUserMapper;
import com.simon.examplus.service.GeneticAlgorithmService;
import com.simon.examplus.service.PaperService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.nio.charset.StandardCharsets;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
public class PaperServiceImpl implements PaperService {

    private final ExamPaperMapper paperMapper;
    private final PaperQuestionMapper paperQuestionMapper;
    private final QuestionMapper questionMapper;
    private final GeneticAlgorithmService geneticAlgorithmService;
    private final SysUserMapper userMapper;

    @Override
    public Page<ExamPaper> page(int current, int size, String title, String subject, Integer status, Long teacherId) {
        boolean isAdmin = isAdmin(teacherId);
        LambdaQueryWrapper<ExamPaper> wrapper = new LambdaQueryWrapper<ExamPaper>()
                .eq(ExamPaper::getDeleted, 0)
                .eq(teacherId != null && !isAdmin, ExamPaper::getTeacherId, teacherId)
                .like(StringUtils.hasText(title), ExamPaper::getTitle, title)
                .eq(StringUtils.hasText(subject), ExamPaper::getSubject, subject)
                .eq(status != null, ExamPaper::getStatus, status)
                .orderByDesc(ExamPaper::getCreateTime);
        Page<ExamPaper> page = paperMapper.selectPage(new Page<>(current, size), wrapper);
        // 填充题目列表
        page.getRecords().forEach(p -> p.setQuestions(
                paperQuestionMapper.selectWithQuestionByPaperId(p.getId())
        ));
        return page;
    }

    @Override
    public ExamPaper getDetail(Long id) {
        ExamPaper paper = paperMapper.selectById(id);
        if (paper == null) throw new BusinessException(ResultCode.PAPER_NOT_FOUND);
        paper.setQuestions(paperQuestionMapper.selectWithQuestionByPaperId(id));
        return paper;
    }

    @Override
    @Transactional
    public ExamPaper create(PaperCreateRequest req, Long teacherId) {
        ExamPaper paper = buildPaper(req.getTitle(), req.getSubject(), req.getDuration(),
                req.getDescription(), teacherId, 1, "manual");
        // 计算总分和平均难度
        BigDecimal total = req.getQuestions().stream()
                .map(q -> q.getScore() != null ? q.getScore() : BigDecimal.ZERO)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
        paper.setTotalScore(total);
        paperMapper.insert(paper);

        // 保存题目关联
        saveQuestions(paper.getId(), req.getQuestions());
        ExamPaper detail = getDetail(paper.getId());
        refreshAndPersistQuality(detail);
        return getDetail(paper.getId());
    }

    @Override
    @Transactional
    public ExamPaper geneticCreate(GeneticPaperRequest req, Long teacherId) {
        log.info("开始遗传算法组卷: subject={}", req.getSubject());

        // 运行遗传算法
        List<Question> selected = geneticAlgorithmService.run(req);
        log.info("遗传算法选出 {} 道题目", selected.size());

        // 构建试卷
        ExamPaper paper = buildPaper(req.getTitle(), req.getSubject(), req.getDuration(),
                req.getDescription(), teacherId, 2, "ai");
        if (req.getKnowledgePoints() != null && !req.getKnowledgePoints().isEmpty()) {
            try {
                paper.setKnowledgePoints(new com.fasterxml.jackson.databind.ObjectMapper()
                        .writeValueAsString(req.getKnowledgePoints()));
            } catch (Exception ignored) {}
        }

        // 计算总分
        BigDecimal total = BigDecimal.ZERO;
        for (Question q : selected) {
            BigDecimal score = req.getScorePerType() != null
                    ? req.getScorePerType().getOrDefault(q.getType(), q.getScore())
                    : q.getScore();
            total = total.add(score != null ? score : BigDecimal.valueOf(5));
        }
        paper.setTotalScore(total);

        // 计算平均难度
        if (!selected.isEmpty()) {
            double avgDiff = selected.stream()
                    .mapToInt(Question::getDifficulty).average().orElse(2.0);
            paper.setDifficultyAvg(BigDecimal.valueOf(avgDiff).setScale(2, RoundingMode.HALF_UP));
        }

        paperMapper.insert(paper);

        // 保存题目关联
        List<PaperCreateRequest.PaperQuestionItem> items = new ArrayList<>();
        for (int i = 0; i < selected.size(); i++) {
            Question q = selected.get(i);
            PaperCreateRequest.PaperQuestionItem item = new PaperCreateRequest.PaperQuestionItem();
            item.setQuestionId(q.getId());
            item.setSortOrder(i + 1);
            if (req.getScorePerType() != null) {
                item.setScore(req.getScorePerType().getOrDefault(q.getType(), q.getScore()));
            } else {
                item.setScore(q.getScore());
            }
            items.add(item);
        }
        saveQuestions(paper.getId(), items);
        ExamPaper detail = getDetail(paper.getId());
        refreshAndPersistQuality(detail);
        return getDetail(paper.getId());
    }

    @Override
    @Transactional
    public ExamPaper update(Long id, PaperCreateRequest req, Long teacherId) {
        ExamPaper paper = getDetail(id);
        if (!paper.getTeacherId().equals(teacherId)) {
            throw new BusinessException(ResultCode.FORBIDDEN);
        }
        paper.setTitle(req.getTitle());
        paper.setSubject(req.getSubject());
        paper.setDuration(req.getDuration());
        paper.setDescription(req.getDescription());

        BigDecimal total = req.getQuestions().stream()
                .map(q -> q.getScore() != null ? q.getScore() : BigDecimal.ZERO)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
        paper.setTotalScore(total);
        paperMapper.updateById(paper);

        // 重建题目关联
        paperQuestionMapper.deleteByPaperId(id);
        saveQuestions(id, req.getQuestions());
        ExamPaper detail = getDetail(id);
        refreshAndPersistQuality(detail);
        return getDetail(id);
    }

    @Override
    @Transactional
    public void delete(Long id, Long teacherId) {
        ExamPaper paper = paperMapper.selectById(id);
        if (paper == null) throw new BusinessException(ResultCode.PAPER_NOT_FOUND);
        ensureTeacherCanAccess(paper.getTeacherId(), teacherId);
        paperMapper.deleteById(id);
        paperQuestionMapper.deleteByPaperId(id);
    }

    @Override
    public void publish(Long id, Long teacherId) {
        ExamPaper paper = paperMapper.selectById(id);
        if (paper == null) throw new BusinessException(ResultCode.PAPER_NOT_FOUND);
        ensureTeacherCanAccess(paper.getTeacherId(), teacherId);
        paper.setStatus(1);
        paperMapper.updateById(paper);
    }

    @Override
    public PaperQualityReport qualityReport(Long id, Long teacherId) {
        ExamPaper paper = getDetail(id);
        ensureTeacherCanAccess(paper.getTeacherId(), teacherId);
        return buildQualityReport(paper);
    }

    @Override
    @Transactional
    public ExamPaper replaceQuestion(Long id, ReplaceQuestionRequest req, Long teacherId) {
        ExamPaper paper = getDetail(id);
        ensureTeacherCanAccess(paper.getTeacherId(), teacherId);

        List<PaperQuestion> questions = new ArrayList<>(paper.getQuestions() == null ? List.of() : paper.getQuestions());
        PaperQuestion current = questions.stream()
                .filter(pq -> pq.getQuestionId().equals(req.getQuestionId()))
                .findFirst()
                .orElseThrow(() -> new BusinessException(ResultCode.PARAM_ERROR.getCode(), "原题目不在试卷中"));

        Question currentQ = current.getQuestion();
        if (currentQ == null) {
            currentQ = questionMapper.selectById(current.getQuestionId());
            if (currentQ == null) throw new BusinessException(ResultCode.QUESTION_NOT_FOUND);
        }

        Integer targetDifficulty = req.getTargetDifficulty() != null ? req.getTargetDifficulty() : currentQ.getDifficulty();
        Set<Long> existingIds = questions.stream().map(PaperQuestion::getQuestionId).collect(Collectors.toSet());

        LambdaQueryWrapper<Question> wrapper = new LambdaQueryWrapper<Question>()
                .eq(Question::getDeleted, 0)
                .eq(Question::getSubject, currentQ.getSubject())
                .eq(Question::getType, currentQ.getType())
                .eq(Question::getDifficulty, targetDifficulty)
                .eq(Question::getReviewStatus, 1)
                .orderByAsc(Question::getUseCount)
                .orderByDesc(Question::getCreateTime);

        List<Question> candidates = questionMapper.selectList(wrapper);
        Question replacement = candidates.stream()
                .filter(q -> !existingIds.contains(q.getId()))
                .findFirst()
                .orElseThrow(() -> new BusinessException(ResultCode.PARAM_ERROR.getCode(), "没有可替换题目，请放宽条件后重试"));

        current.setQuestionId(replacement.getId());
        current.setQuestion(replacement);
        if (replacement.getScore() != null && replacement.getScore().compareTo(BigDecimal.ZERO) > 0) {
            current.setScore(replacement.getScore());
        }
        paperQuestionMapper.updateById(current);

        ExamPaper latest = getDetail(id);
        refreshAndPersistQuality(latest);
        return getDetail(id);
    }

    @Override
    public byte[] exportPaper(Long id, Long teacherId, boolean includeAnswer) {
        ExamPaper paper = getDetail(id);
        ensureTeacherCanAccess(paper.getTeacherId(), teacherId);
        StringBuilder sb = new StringBuilder();
        sb.append("""
                <html>
                <head>
                <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
                <style>
                body { font-family: SimSun, serif; line-height: 1.7; font-size: 12pt; color: #222; }
                h1 { text-align: center; font-size: 18pt; margin-bottom: 12px; }
                .meta { margin-bottom: 20px; }
                .meta p { margin: 4px 0; }
                .question { margin: 18px 0; page-break-inside: avoid; }
                .title { font-weight: bold; margin-bottom: 6px; }
                .option { margin-left: 20px; }
                .answer { margin-top: 8px; color: #444; }
                .explanation { margin-top: 4px; color: #555; }
                </style>
                </head>
                <body>
                """);
        sb.append("<h1>").append(escapeHtml(paper.getTitle())).append("</h1>");
        sb.append("<div class='meta'>");
        sb.append("<p>学科：").append(escapeHtml(nullToEmpty(paper.getSubject())))
                .append("　　总分：").append(paper.getTotalScore() == null ? "0" : paper.getTotalScore().stripTrailingZeros().toPlainString())
                .append("分　　时长：").append(paper.getDuration() == null ? 0 : paper.getDuration()).append("分钟</p>");
        if (StringUtils.hasText(paper.getDescription())) {
            sb.append("<p>说明：").append(escapeHtml(paper.getDescription())).append("</p>");
        }
        sb.append("</div>");

        List<PaperQuestion> questions = paper.getQuestions() == null ? List.of() : paper.getQuestions();
        for (int i = 0; i < questions.size(); i++) {
            PaperQuestion pq = questions.get(i);
            Question q = pq.getQuestion();
            if (q == null) continue;
            sb.append("<div class='question'>");
            sb.append("<div class='title'>").append(i + 1).append(". ")
                    .append(escapeHtml(q.getTitle())).append(" （")
                    .append(typeLabel(q.getType())).append("，")
                    .append(pq.getScore() == null ? "0" : pq.getScore().stripTrailingZeros().toPlainString()).append("分）</div>");

            List<String> options = parseOptionValues(q.getOptions());
            for (int j = 0; j < options.size(); j++) {
                sb.append("<div class='option'>")
                        .append((char) ('A' + j)).append(". ")
                        .append(escapeHtml(options.get(j)))
                        .append("</div>");
            }

            if (includeAnswer && StringUtils.hasText(q.getAnswer())) {
                sb.append("<div class='answer'>答案：").append(escapeHtml(q.getAnswer())).append("</div>");
            }
            if (includeAnswer && StringUtils.hasText(q.getExplanation())) {
                sb.append("<div class='explanation'>解析：").append(escapeHtml(q.getExplanation())).append("</div>");
            }
            sb.append("</div>");
        }
        sb.append("</body></html>");
        return sb.toString().getBytes(StandardCharsets.UTF_8);
    }

    // ===== 私有辅助 =====

    private ExamPaper buildPaper(String title, String subject, Integer duration,
                                  String description, Long teacherId, Integer composeType, String generateMode) {
        ExamPaper paper = new ExamPaper();
        paper.setTitle(title);
        paper.setSubject(subject);
        paper.setDuration(duration);
        paper.setDescription(description);
        paper.setTeacherId(teacherId);
        paper.setComposeType(composeType);
        paper.setGenerateMode(generateMode);
        paper.setStatus(0);
        return paper;
    }

    private void saveQuestions(Long paperId, List<PaperCreateRequest.PaperQuestionItem> items) {
        for (int i = 0; i < items.size(); i++) {
            var item = items.get(i);
            PaperQuestion pq = new PaperQuestion();
            pq.setPaperId(paperId);
            pq.setQuestionId(item.getQuestionId());
            pq.setScore(item.getScore() != null ? item.getScore() : BigDecimal.valueOf(5));
            pq.setSortOrder(item.getSortOrder() != null ? item.getSortOrder() : i + 1);
            pq.setSection(item.getSection());
            paperQuestionMapper.insert(pq);
        }
    }

    private void refreshAndPersistQuality(ExamPaper paper) {
        PaperQualityReport report = buildQualityReport(paper);
        paper.setQualityScore(report.getQualityScore());
        try {
            String reportJson = new com.fasterxml.jackson.databind.ObjectMapper().writeValueAsString(report);
            paper.setQualityReportJson(reportJson);
        } catch (Exception ignored) {
            // 忽略序列化异常，不影响主流程
        }

        if (paper.getQuestions() != null && !paper.getQuestions().isEmpty()) {
            BigDecimal total = paper.getQuestions().stream()
                    .map(pq -> pq.getScore() != null ? pq.getScore() : BigDecimal.ZERO)
                    .reduce(BigDecimal.ZERO, BigDecimal::add);
            paper.setTotalScore(total);
            paper.setDifficultyAvg(report.getAvgDifficulty());
        }
        paperMapper.updateById(paper);
    }

    private PaperQualityReport buildQualityReport(ExamPaper paper) {
        List<PaperQuestion> questions = paper.getQuestions() == null ? List.of() : paper.getQuestions();
        PaperQualityReport report = new PaperQualityReport();
        report.setPaperId(paper.getId());

        if (questions.isEmpty()) {
            report.setTotalScore(BigDecimal.ZERO);
            report.setAvgDifficulty(BigDecimal.ZERO);
            report.setDifficultyDistribution(Map.of());
            report.setTypeDistribution(Map.of());
            report.setTypeScoreDistribution(Map.of());
            report.setSubjectCoverage(0);
            report.setKnowledgeCoverage(BigDecimal.ZERO);
            report.setDuplicateRate(BigDecimal.ZERO);
            report.setQualityScore(BigDecimal.ZERO);
            return report;
        }

        BigDecimal totalScore = BigDecimal.ZERO;
        Map<Integer, Integer> difficultyDist = new HashMap<>();
        Map<Integer, Integer> typeDist = new HashMap<>();
        Map<Integer, BigDecimal> typeScoreDist = new HashMap<>();
        Set<String> subjectSet = new HashSet<>();
        Set<Long> uniqueQ = new HashSet<>();
        int duplicateCount = 0;

        BigDecimal diffSum = BigDecimal.ZERO;
        for (PaperQuestion pq : questions) {
            Question q = pq.getQuestion();
            BigDecimal score = pq.getScore() != null ? pq.getScore() : BigDecimal.ZERO;
            totalScore = totalScore.add(score);

            if (q != null) {
                Integer diff = q.getDifficulty() != null ? q.getDifficulty() : 2;
                difficultyDist.put(diff, difficultyDist.getOrDefault(diff, 0) + 1);
                Integer type = q.getType() != null ? q.getType() : 0;
                typeDist.put(type, typeDist.getOrDefault(type, 0) + 1);
                typeScoreDist.put(type, typeScoreDist.getOrDefault(type, BigDecimal.ZERO).add(score));
                if (q.getSubject() != null) subjectSet.add(q.getSubject());
                diffSum = diffSum.add(BigDecimal.valueOf(diff));
            }

            if (!uniqueQ.add(pq.getQuestionId())) {
                duplicateCount++;
            }
        }

        BigDecimal avgDifficulty = diffSum.divide(BigDecimal.valueOf(questions.size()), 2, RoundingMode.HALF_UP);
        BigDecimal duplicateRate = BigDecimal.valueOf(duplicateCount)
                .divide(BigDecimal.valueOf(questions.size()), 4, RoundingMode.HALF_UP);

        BigDecimal knowledgeCoverage = calcKnowledgeCoverage(paper, questions);

        // 简单评分模型：重复率越低、难度越接近2、题型越均衡，得分越高
        BigDecimal duplicatePenalty = duplicateRate.multiply(BigDecimal.valueOf(40));
        BigDecimal diffPenalty = avgDifficulty.subtract(BigDecimal.valueOf(2)).abs().multiply(BigDecimal.valueOf(20));
        int nonZeroTypeCount = (int) typeDist.values().stream().filter(v -> v > 0).count();
        BigDecimal diversityBonus = BigDecimal.valueOf(Math.min(nonZeroTypeCount * 3, 15));
        BigDecimal score = BigDecimal.valueOf(100).subtract(duplicatePenalty).subtract(diffPenalty).add(diversityBonus);
        if (score.compareTo(BigDecimal.ZERO) < 0) score = BigDecimal.ZERO;
        if (score.compareTo(BigDecimal.valueOf(100)) > 0) score = BigDecimal.valueOf(100);

        report.setTotalScore(totalScore.setScale(1, RoundingMode.HALF_UP));
        report.setAvgDifficulty(avgDifficulty);
        report.setDifficultyDistribution(difficultyDist.entrySet().stream()
                .sorted(Map.Entry.comparingByKey())
                .collect(Collectors.toMap(Map.Entry::getKey, Map.Entry::getValue, (a, b) -> a, java.util.LinkedHashMap::new)));
        report.setTypeDistribution(typeDist.entrySet().stream()
                .sorted(Map.Entry.comparingByKey())
                .collect(Collectors.toMap(Map.Entry::getKey, Map.Entry::getValue, (a, b) -> a, java.util.LinkedHashMap::new)));
        report.setTypeScoreDistribution(typeScoreDist.entrySet().stream()
                .sorted(Map.Entry.comparingByKey())
                .collect(Collectors.toMap(Map.Entry::getKey, e -> e.getValue().setScale(1, RoundingMode.HALF_UP), (a, b) -> a, java.util.LinkedHashMap::new)));
        report.setSubjectCoverage(subjectSet.size());
        report.setKnowledgeCoverage(knowledgeCoverage.setScale(4, RoundingMode.HALF_UP));
        report.setDuplicateRate(duplicateRate.setScale(4, RoundingMode.HALF_UP));
        report.setQualityScore(score.setScale(1, RoundingMode.HALF_UP));
        return report;
    }

    private BigDecimal calcKnowledgeCoverage(ExamPaper paper, List<PaperQuestion> questions) {
        if (paper.getKnowledgePoints() == null || paper.getKnowledgePoints().isBlank()) {
            return BigDecimal.ONE;
        }
        try {
            List<String> points = new com.fasterxml.jackson.databind.ObjectMapper()
                    .readValue(paper.getKnowledgePoints(), new com.fasterxml.jackson.core.type.TypeReference<List<String>>() {});
            points = points.stream().filter(s -> s != null && !s.isBlank()).map(String::trim).toList();
            if (points.isEmpty()) return BigDecimal.ONE;

            int covered = 0;
            for (String p : points) {
                boolean hit = questions.stream().anyMatch(pq -> {
                    Question q = pq.getQuestion();
                    if (q == null) return false;
                    String title = q.getTitle() == null ? "" : q.getTitle();
                    String explanation = q.getExplanation() == null ? "" : q.getExplanation();
                    return title.contains(p) || explanation.contains(p);
                });
                if (hit) covered++;
            }
            return BigDecimal.valueOf(covered)
                    .divide(BigDecimal.valueOf(points.size()), 4, RoundingMode.HALF_UP);
        } catch (Exception ignored) {
            return BigDecimal.ONE;
        }
    }

    private void ensureTeacherCanAccess(Long ownerId, Long userId) {
        if (userId == null) {
            throw new BusinessException(ResultCode.FORBIDDEN);
        }
        var user = userMapper.selectById(userId);
        if (user != null && "ADMIN".equals(user.getRole())) {
            return;
        }
        if (ownerId != null && ownerId.equals(userId)) {
            return;
        }
        throw new BusinessException(ResultCode.FORBIDDEN);
    }

    private String typeLabel(Integer type) {
        return switch (type == null ? 0 : type) {
            case 1 -> "单选题";
            case 2 -> "多选题";
            case 3 -> "判断题";
            case 4 -> "填空题";
            case 5 -> "简答题";
            default -> "题目";
        };
    }

    private List<String> parseOptionValues(String optionsJson) {
        if (!StringUtils.hasText(optionsJson)) {
            return List.of();
        }
        try {
            com.fasterxml.jackson.databind.JsonNode arr = new com.fasterxml.jackson.databind.ObjectMapper().readTree(optionsJson);
            List<String> values = new ArrayList<>();
            if (arr.isArray()) {
                for (com.fasterxml.jackson.databind.JsonNode node : arr) {
                    if (node.isObject()) {
                        values.add(node.path("value").asText(""));
                    } else {
                        values.add(node.asText(""));
                    }
                }
            }
            return values.stream().filter(StringUtils::hasText).toList();
        } catch (Exception ex) {
            log.warn("解析题目选项失败，question options={}", optionsJson);
            return List.of();
        }
    }

    private String nullToEmpty(String value) {
        return value == null ? "" : value;
    }

    private String escapeHtml(String value) {
        if (value == null) return "";
        return value
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;")
                .replace("\n", "<br/>");
    }

    private boolean isAdmin(Long userId) {
        if (userId == null) return false;
        var user = userMapper.selectById(userId);
        return user != null && "ADMIN".equals(user.getRole());
    }
}
