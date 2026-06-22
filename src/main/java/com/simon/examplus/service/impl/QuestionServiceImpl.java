package com.simon.examplus.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.simon.examplus.common.ResultCode;
import com.simon.examplus.dto.question.AiGenerateRequest;
import com.simon.examplus.dto.question.QuestionCreateRequest;
import com.simon.examplus.dto.question.QuestionQueryRequest;
import com.simon.examplus.entity.AiGenerationLog;
import com.simon.examplus.entity.Question;
import com.simon.examplus.entity.QuestionKnowledgePoint;
import com.simon.examplus.exception.BusinessException;
import com.simon.examplus.mapper.AiGenerationLogMapper;
import com.simon.examplus.mapper.QuestionKnowledgePointMapper;
import com.simon.examplus.mapper.QuestionMapper;
import com.simon.examplus.mapper.SysUserMapper;
import com.simon.examplus.service.AiService;
import com.simon.examplus.service.QuestionService;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.JsonNode;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import java.util.LinkedHashSet;
import java.util.Set;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
public class QuestionServiceImpl implements QuestionService {

    private final QuestionMapper questionMapper;
    private final SysUserMapper userMapper;
    private final AiService aiService;
    private final AiGenerationLogMapper aiGenerationLogMapper;
    private final QuestionKnowledgePointMapper questionKnowledgePointMapper;
    private final ObjectMapper objectMapper = new ObjectMapper();

    @Override
    public Page<Question> pageQuestions(QuestionQueryRequest query) {
        Page<Question> page = new Page<>(query.getCurrent(), query.getSize());
        Page<Question> result = (Page<Question>) questionMapper.pageQuestions(page, query);
        if (!result.getRecords().isEmpty()) {
            List<Long> qIds = result.getRecords().stream().map(Question::getId).collect(Collectors.toList());
            List<QuestionKnowledgePoint> bindings = questionKnowledgePointMapper.selectByQuestionIds(qIds);
            java.util.Map<Long, List<Long>> kpMap = bindings.stream().collect(
                    Collectors.groupingBy(QuestionKnowledgePoint::getQuestionId,
                            Collectors.mapping(QuestionKnowledgePoint::getKnowledgePointId, Collectors.toList()))
            );
            result.getRecords().forEach(q -> q.setKnowledgePointIds(kpMap.getOrDefault(q.getId(), List.of())));
        }
        return result;
    }

    @Override
    public Question getById(Long id) {
        Question q = questionMapper.selectById(id);
        if (q == null) throw new BusinessException(ResultCode.QUESTION_NOT_FOUND);
        q.setKnowledgePointIds(questionKnowledgePointMapper.selectKnowledgePointIdsByQuestionId(id));
        return q;
    }

    @Override
    @Transactional
    public Question create(QuestionCreateRequest request, Long teacherId) {
        Question q = buildQuestion(request, teacherId);
        q.setSource(1); // 手动录入
        q.setReviewStatus(1); // 手动录入默认通过
        questionMapper.insert(q);
        bindKnowledgePoints(q.getId(), request.getKnowledgePointIds());
        return q;
    }

    @Override
    @Transactional
    public Question update(Long id, QuestionCreateRequest request, Long teacherId) {
        Question existing = getById(id);
        ensureTeacherCanAccess(existing.getTeacherId(), teacherId);
        Question q = buildQuestion(request, existing.getTeacherId());
        q.setId(id);
        q.setSource(existing.getSource()); // 保留来源
        q.setReviewStatus(existing.getReviewStatus());
        q.setReviewerId(existing.getReviewerId());
        q.setReviewTime(existing.getReviewTime());
        q.setRejectReason(existing.getRejectReason());
        questionMapper.updateById(q);
        bindKnowledgePoints(id, request.getKnowledgePointIds());
        return q;
    }

    @Override
    @Transactional
    public void delete(Long id, Long teacherId) {
        Question existing = getById(id);
        ensureTeacherCanAccess(existing.getTeacherId(), teacherId);
        questionMapper.deleteById(id);
    }

    @Override
    @Transactional
    public void batchDelete(List<Long> ids, Long teacherId) {
        for (Long id : ids) {
            Question existing = getById(id);
            ensureTeacherCanAccess(existing.getTeacherId(), teacherId);
        }
        questionMapper.deleteByIds(ids);
    }

    @Override
    @Transactional
    public List<Question> aiGenerate(AiGenerateRequest request, Long teacherId) {
        log.info("AI生成题目请求: subject={}, type={}, difficulty={}, count={}",
                request.getSubject(), request.getType(), request.getDifficulty(), request.getCount());

        String raw;
        long startMs = System.currentTimeMillis();
        try {
            raw = aiService.generateQuestionsRaw(
                    request.getSubject(), request.getKnowledgePoints(),
                    request.getType(), request.getDifficulty(), request.getCount(),
                    request.getExtraRequirement()
            );
        } catch (Exception ex) {
            saveAiGenerateLog(request, teacherId, 0, ex.getMessage());
            throw ex;
        }

        List<Question> result = new ArrayList<>();
        try {
            for (JsonNode node : parseAiQuestionNodes(raw)) {
                Question q = buildAiQuestion(node, request, teacherId);
                if (q == null) continue;
                questionMapper.insert(q);
                result.add(q);
            }
        } catch (Exception e) {
            log.warn("AI生成题目解析失败: {}", e.getMessage());
            // 返回已成功解析的部分
        }
        if (result.isEmpty()) {
            saveAiGenerateLog(request, teacherId, 0, "AI解析后无有效题目");
            throw new BusinessException(ResultCode.AI_GENERATE_ERROR);
        }
        log.info("AI生成并保存 {} 道题目, cost={}ms", result.size(), (System.currentTimeMillis() - startMs));
        saveAiGenerateLog(request, teacherId, 1, null);
        return result;
    }

    @Override
    @Transactional
    public void reviewPass(Long id, Long reviewerId) {
        Question existing = getById(id);
        existing.setReviewStatus(1);
        existing.setReviewerId(reviewerId);
        existing.setReviewTime(java.time.LocalDateTime.now());
        existing.setRejectReason(null);
        questionMapper.updateById(existing);
    }

    @Override
    @Transactional
    public void reviewReject(Long id, String rejectReason, Long reviewerId) {
        Question existing = getById(id);
        existing.setReviewStatus(2);
        existing.setReviewerId(reviewerId);
        existing.setReviewTime(java.time.LocalDateTime.now());
        existing.setRejectReason(rejectReason);
        questionMapper.updateById(existing);
    }

    @Override
    @Transactional
    public void batchReviewPass(List<Long> ids, Long reviewerId) {
        for (Long id : ids) {
            reviewPass(id, reviewerId);
        }
    }

    @Override
    public List<String> listSubjects(Long teacherId) {
        LambdaQueryWrapper<Question> wrapper = new LambdaQueryWrapper<Question>()
                .select(Question::getSubject)
                .eq(Question::getDeleted, 0)
                .groupBy(Question::getSubject)
                .orderByAsc(Question::getSubject);
        return questionMapper.selectObjs(wrapper)
                .stream().map(Object::toString).toList();
    }

    // ======== 私有辅助方法 ========

    private Question buildQuestion(QuestionCreateRequest req, Long teacherId) {
        Question q = new Question();
        q.setTitle(req.getTitle());
        q.setType(req.getType());
        q.setSubject(req.getSubject());
        q.setDifficulty(req.getDifficulty());
        q.setScore(req.getScore() != null ? req.getScore() : BigDecimal.valueOf(5));
        q.setOptions(req.getOptions());
        q.setAnswer(req.getAnswer());
        q.setExplanation(req.getExplanation());
        q.setTeacherId(teacherId);
        q.setUseCount(0);
        return q;
    }

    private void saveAiGenerateLog(AiGenerateRequest request, Long teacherId, Integer status, String errorMsg) {
        try {
            AiGenerationLog logEntity = new AiGenerationLog();
            logEntity.setType("question");
            logEntity.setModel("default");
            logEntity.setParams(objectMapper.writeValueAsString(request));
            logEntity.setPrompt(request.getKnowledgePoints());
            logEntity.setStatus(status);
            logEntity.setErrorMsg(errorMsg);
            logEntity.setTeacherId(teacherId);
            aiGenerationLogMapper.insert(logEntity);
        } catch (Exception ex) {
            log.warn("保存AI生成日志失败: {}", ex.getMessage());
        }
    }

    private void bindKnowledgePoints(Long questionId, List<Long> knowledgePointIds) {
        questionKnowledgePointMapper.deleteByQuestionId(questionId);
        if (knowledgePointIds == null || knowledgePointIds.isEmpty()) {
            return;
        }
        for (Long kpId : knowledgePointIds) {
            if (kpId == null) continue;
            QuestionKnowledgePoint rel = new QuestionKnowledgePoint();
            rel.setQuestionId(questionId);
            rel.setKnowledgePointId(kpId);
            questionKnowledgePointMapper.insert(rel);
        }
    }

    private List<JsonNode> parseAiQuestionNodes(String raw) throws Exception {
        String normalized = normalizeAiJson(raw);
        try {
            JsonNode arr = objectMapper.readTree(normalized);
            if (arr.isArray()) {
                List<JsonNode> nodes = new ArrayList<>();
                arr.forEach(nodes::add);
                return nodes;
            }
        } catch (Exception ex) {
            log.warn("AI生成题目整包解析失败，尝试逐题恢复: {}", ex.getMessage());
        }

        List<JsonNode> recovered = new ArrayList<>();
        for (String obj : extractJsonObjects(normalized)) {
            try {
                recovered.add(objectMapper.readTree(obj));
            } catch (Exception ex) {
                log.warn("AI生成题目单题解析失败，已跳过: {}", ex.getMessage());
            }
        }
        return recovered;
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

    private List<String> extractJsonObjects(String text) {
        List<String> objects = new ArrayList<>();
        boolean inString = false;
        boolean escaping = false;
        int depth = 0;
        int start = -1;

        for (int i = 0; i < text.length(); i++) {
            char ch = text.charAt(i);
            if (escaping) {
                escaping = false;
                continue;
            }
            if (ch == '\\' && inString) {
                escaping = true;
                continue;
            }
            if (ch == '"') {
                inString = !inString;
                continue;
            }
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

    private Question buildAiQuestion(JsonNode node, AiGenerateRequest request, Long teacherId) throws Exception {
        String title = node.path("title").asText("").trim();
        String answer = node.path("answer").asText("").trim();
        if (title.isEmpty() || answer.isEmpty()) {
            return null;
        }

        Question q = new Question();
        q.setTitle(title);
        q.setType(request.getType());
        q.setSubject(request.getSubject());
        q.setDifficulty(request.getDifficulty());
        q.setScore(BigDecimal.valueOf(5));
        q.setAnswer(answer);
        q.setExplanation(node.path("explanation").asText(""));
        q.setSource(2);
        q.setReviewStatus(0);
        q.setTeacherId(teacherId);
        q.setUseCount(0);

        JsonNode opts = node.path("options");
        if (opts.isArray() && opts.size() > 0) {
            List<java.util.Map<String, String>> optList = new ArrayList<>();
            Set<String> seen = new LinkedHashSet<>();
            for (int i = 0; i < opts.size(); i++) {
                String value = opts.get(i).asText("").trim();
                if (value.isEmpty() || !seen.add(value)) continue;
                optList.add(java.util.Map.of(
                        "key", String.valueOf((char) ('A' + optList.size())),
                        "value", value
                ));
            }
            if (!optList.isEmpty()) {
                q.setOptions(objectMapper.writeValueAsString(optList));
            }
        }
        return q;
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

}
