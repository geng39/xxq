package com.simon.examplus.service.impl;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.simon.examplus.dto.analysis.*;
import com.simon.examplus.entity.KnowledgePoint;
import com.simon.examplus.entity.Question;
import com.simon.examplus.entity.QuestionKnowledgePoint;
import com.simon.examplus.mapper.KnowledgePointMapper;
import com.simon.examplus.mapper.LearningAnalysisMapper;
import com.simon.examplus.mapper.QuestionKnowledgePointMapper;
import com.simon.examplus.mapper.QuestionMapper;
import com.simon.examplus.service.AiService;
import com.simon.examplus.service.LearningAnalysisService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.*;
import java.util.concurrent.CompletableFuture;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
public class LearningAnalysisServiceImpl implements LearningAnalysisService {

    private final LearningAnalysisMapper analysisMapper;
    private final KnowledgePointMapper knowledgePointMapper;
    private final QuestionKnowledgePointMapper questionKnowledgePointMapper;
    private final QuestionMapper questionMapper;
    private final AiService aiService;
    private final ObjectMapper objectMapper = new ObjectMapper();

    @Override
    public List<KnowledgeErrorRateDTO> getKnowledgeErrorRates(Long examId) {
        return analysisMapper.selectKnowledgeErrorRates(examId);
    }

    @Override
    public List<HighFrequencyErrorDTO> getHighFrequencyErrors(Long examId, int topN) {
        int limit = topN > 0 ? topN : 10;
        List<HighFrequencyErrorDTO> errors = analysisMapper.selectHighFrequencyErrors(examId, limit);
        for (HighFrequencyErrorDTO error : errors) {
            List<Long> kpIds = questionKnowledgePointMapper.selectKnowledgePointIdsByQuestionId(error.getQuestionId());
            if (!kpIds.isEmpty()) {
                List<String> names = kpIds.stream()
                        .map(knowledgePointMapper::selectById)
                        .filter(Objects::nonNull)
                        .map(KnowledgePoint::getName)
                        .collect(Collectors.toList());
                error.setKnowledgePointNames(names);
            } else {
                error.setKnowledgePointNames(List.of());
            }
        }
        return errors;
    }

    @Override
    public List<Question> generateVariantQuestions(VariantQuestionRequest req) {
        String extraReq = String.format(
                "该知识点学生错误率为%.1f%%，请生成考查同类知识的变式题，难度保持在%s级别，" +
                "避免与常见例题完全相同，侧重考查学生容易混淆或忽略的细节",
                req.getErrorRate() != null ? req.getErrorRate() : 0.0,
                difficultyName(req.getDifficulty())
        );
        String raw = aiService.generateQuestionsRaw(
                req.getSubject(), req.getKnowledgePointName(),
                req.getType(), req.getDifficulty(), req.getCount(), extraReq
        );
        return parsePreviewQuestions(raw, req.getType(), req.getSubject(), req.getDifficulty());
    }

    @Override
    public List<Question> generateLadderQuestions(LadderQuestionRequest req) {
        String[] labels = {"简单", "中等", "困难"};
        // 三个难度并行请求 AI，总耗时 ≈ 单次最慢请求的时间
        List<CompletableFuture<List<Question>>> futures = new ArrayList<>();
        for (int i = 0; i < 3; i++) {
            final int diff = i + 1;
            final String label = labels[i];
            final int layerNum = i + 1;
            CompletableFuture<List<Question>> future = CompletableFuture.supplyAsync(() -> {
                String extraReq = String.format(
                        "这是针对薄弱知识点的分层巩固练习（第%d层，%s难度），" +
                        "请确保题目难度符合定位，循序渐进地帮助学生建立对该知识点的理解",
                        layerNum, label
                );
                try {
                    String raw = aiService.generateQuestionsRaw(
                            req.getSubject(), req.getKnowledgePointName(),
                            req.getType(), diff, req.getCountPerLevel(), extraReq
                    );
                    return parsePreviewQuestions(raw, req.getType(), req.getSubject(), diff);
                } catch (Exception e) {
                    log.warn("生成{}难度分层题失败: {}", label, e.getMessage());
                    return List.of();
                }
            });
            futures.add(future);
        }

        // 按难度顺序（简单→中等→困难）合并结果
        List<Question> all = new ArrayList<>();
        for (CompletableFuture<List<Question>> f : futures) {
            try {
                all.addAll(f.get());
            } catch (Exception e) {
                log.warn("获取分层题结果失败: {}", e.getMessage());
            }
        }
        return all;
    }

    @Override
    @Transactional
    public List<Long> savePreviewQuestions(List<SaveQuestionsRequest.PreviewQuestion> questions, Long teacherId) {
        List<Long> ids = new ArrayList<>();
        for (SaveQuestionsRequest.PreviewQuestion pq : questions) {
            if (pq.getTitle() == null || pq.getTitle().isBlank()) continue;
            Question q = new Question();
            q.setTitle(pq.getTitle());
            q.setType(pq.getType());
            q.setSubject(pq.getSubject());
            q.setDifficulty(pq.getDifficulty());
            q.setScore(BigDecimal.valueOf(5));
            q.setOptions(pq.getOptions());
            q.setAnswer(pq.getAnswer() != null ? pq.getAnswer() : "");
            q.setExplanation(pq.getExplanation());
            q.setSource(2);
            q.setReviewStatus(1); // 教师从学情分析生成的题目，直接通过审核
            q.setTeacherId(teacherId);
            q.setUseCount(0);
            questionMapper.insert(q);

            if (pq.getKnowledgePointId() != null) {
                QuestionKnowledgePoint rel = new QuestionKnowledgePoint();
                rel.setQuestionId(q.getId());
                rel.setKnowledgePointId(pq.getKnowledgePointId());
                questionKnowledgePointMapper.insert(rel);
            }
            ids.add(q.getId());
        }
        return ids;
    }

    // ======== 私有方法 ========

    private List<Question> parsePreviewQuestions(String raw, int type, String subject, int difficulty) {
        List<Question> result = new ArrayList<>();
        String normalized = normalizeAiJson(raw);
        // 优先整体解析
        try {
            JsonNode arr = objectMapper.readTree(normalized);
            if (arr.isArray()) {
                for (JsonNode node : arr) {
                    Question q = buildPreviewQuestion(node, type, subject, difficulty);
                    if (q != null) result.add(q);
                }
                return result;
            }
        } catch (Exception e) {
            log.warn("AI题目整包解析失败，尝试逐题恢复: {}", e.getMessage());
        }
        // 兜底：逐对象提取（应对 JSON 末尾截断）
        for (String obj : extractJsonObjects(normalized)) {
            try {
                JsonNode node = objectMapper.readTree(obj);
                Question q = buildPreviewQuestion(node, type, subject, difficulty);
                if (q != null) result.add(q);
            } catch (Exception e) {
                log.warn("单题解析跳过: {}", e.getMessage());
            }
        }
        return result;
    }

    private List<String> extractJsonObjects(String text) {
        List<String> objects = new ArrayList<>();
        boolean inString = false;
        boolean escaping = false;
        int depth = 0;
        int start = -1;
        for (int i = 0; i < text.length(); i++) {
            char ch = text.charAt(i);
            if (escaping) { escaping = false; continue; }
            if (ch == '\\' && inString) { escaping = true; continue; }
            if (ch == '"') { inString = !inString; continue; }
            if (inString) continue;
            if (ch == '{') {
                if (depth == 0) start = i;
                depth++;
            } else if (ch == '}') {
                if (depth > 0) depth--;
                if (depth == 0 && start >= 0) {
                    objects.add(text.substring(start, i + 1));
                    start = -1;
                }
            }
        }
        return objects;
    }

    private Question buildPreviewQuestion(JsonNode node, int type, String subject, int difficulty) {
        String title = node.path("title").asText("").trim();
        String answer = node.path("answer").asText("").trim();
        if (title.isEmpty()) return null;

        Question q = new Question();
        q.setTitle(title);
        q.setType(type);
        q.setSubject(subject);
        q.setDifficulty(difficulty);
        q.setScore(BigDecimal.valueOf(5));
        q.setAnswer(answer);
        q.setExplanation(node.path("explanation").asText(""));
        q.setSource(2);
        q.setReviewStatus(0);
        q.setUseCount(0);

        try {
            JsonNode opts = node.path("options");
            if (opts.isArray() && opts.size() > 0) {
                List<Map<String, String>> optList = new ArrayList<>();
                for (int i = 0; i < opts.size(); i++) {
                    String value = opts.get(i).asText("").trim();
                    if (!value.isEmpty()) {
                        optList.add(Map.of(
                                "key", String.valueOf((char) ('A' + optList.size())),
                                "value", value
                        ));
                    }
                }
                if (!optList.isEmpty()) {
                    q.setOptions(objectMapper.writeValueAsString(optList));
                }
            }
        } catch (Exception e) {
            log.warn("解析题目选项失败: {}", e.getMessage());
        }
        return q;
    }

    private String normalizeAiJson(String raw) {
        String text = raw == null ? "" : raw.trim();
        if (text.startsWith("```")) {
            text = text.replaceFirst("^```(?:json)?\\s*", "");
            text = text.replaceFirst("\\s*```$", "");
        }
        int start = text.indexOf('[');
        int end = text.lastIndexOf(']');
        if (start >= 0 && end > start) {
            return text.substring(start, end + 1);
        }
        return text;
    }

    private String difficultyName(Integer difficulty) {
        if (difficulty == null) return "中等";
        return switch (difficulty) {
            case 1 -> "简单";
            case 3 -> "困难";
            default -> "中等";
        };
    }
}
