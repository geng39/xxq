package com.simon.examplus.service.impl;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.simon.examplus.config.AiConfig;
import com.simon.examplus.service.AiService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.*;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;
import org.springframework.web.client.RestTemplate;

import java.util.*;

@Slf4j
@Service
@RequiredArgsConstructor
public class AiServiceImpl implements AiService {

    private final AiConfig aiConfig;
    private final RestTemplate aiRestTemplate;
    private final ObjectMapper objectMapper = new ObjectMapper();

    @Override
    public AiGradeResult gradeSubjectiveAnswer(String questionTitle, String correctAnswer,
                                                String studentAnswer, double maxScore) {
        if (isBlankAnswer(studentAnswer)) {
            return new AiGradeResult(0, "未作答，得 0 分");
        }
        if (!aiConfig.isEnabled()) {
            return new AiGradeResult(maxScore * 0.7, "AI批改未启用，给予默认分数");
        }
        String systemPrompt = """
                你是一位专业教师，负责批改学生的简答题。请根据参考答案对学生答案进行评分。
                返回格式必须严格为JSON: {"score": 数字, "comment": "评语"}
                分数范围: 0到满分。评语要具体，指出优缺点。
                """;
        String userMsg = String.format("""
                题目: %s
                满分: %.1f分
                参考答案: %s
                学生答案: %s
                请给出评分和评语(JSON格式)。
                """, questionTitle, maxScore, correctAnswer, studentAnswer);

        List<Map<String, String>> messages = List.of(
                Map.of("role", "user", "content", userMsg)
        );
        try {
            String content = chat(messages, systemPrompt);
            // 提取JSON内容（可能包裹在```json...```中）
            content = content.trim();
            if (content.startsWith("```")) {
                int start = content.indexOf('{');
                int end = content.lastIndexOf('}') + 1;
                if (start >= 0 && end > start) content = content.substring(start, end);
            }
            JsonNode node = objectMapper.readTree(content);
            double score = node.path("score").asDouble(maxScore * 0.6);
            score = Math.min(score, maxScore);
            String comment = node.path("comment").asText("已批改");
            return new AiGradeResult(score, comment);
        } catch (Exception e) {
            log.warn("AI批改解析失败: {}", e.getMessage());
            return new AiGradeResult(maxScore * 0.6, "AI批改异常，已给予基础分数");
        }
    }

    @Override
    public String chat(List<Map<String, String>> messages, String systemPrompt) {
        return chatInternal(messages, systemPrompt, 1000);
    }

    @Override
    public String generateQuestionsRaw(String subject, String knowledgePoints, int type, int difficulty, int count,
                                       String extraRequirement) {
        String[] typeNames = {"", "单选题", "多选题", "判断题", "填空题", "简答题"};
        String[] diffNames = {"", "简单", "中等", "困难"};
        String typeName = type >= 1 && type <= 5 ? typeNames[type] : "单选题";
        String diffName = difficulty >= 1 && difficulty <= 3 ? diffNames[difficulty] : "中等";
        String requirement = (extraRequirement == null || extraRequirement.isBlank())
                ? "无"
                : extraRequirement.trim();

        String prompt = String.format("""
                请生成%d道关于"%s"的%s，难度：%s，知识点：%s。
                额外要求：%s。
                每道题必须是完整的JSON对象，整体返回一个JSON数组，格式如下：
                [{"title":"题目内容","options":["选项A","选项B","选项C","选项D"],"answer":"A","explanation":"解析"}]
                注意：options仅单选题和多选题需要，判断题answer为"正确"或"错误"，填空题和简答题无options字段。
                只返回JSON数组，不要其他内容。
                """, count, subject, typeName, diffName, knowledgePoints, requirement);

        List<Map<String, String>> messages = List.of(Map.of("role", "user", "content", prompt));
        // 题目生成需要更大的 token 上限，避免长解析被截断
        return chatInternal(messages, "你是专业出题老师，专门出高质量的考试题目。", 4000);
    }

    private String chatInternal(List<Map<String, String>> messages, String systemPrompt, int maxTokens) {
        if (!aiConfig.isEnabled()) {
            return "AI服务未启用，请配置API Key。";
        }
        try {
            List<Map<String, String>> fullMessages = new ArrayList<>();
            if (systemPrompt != null && !systemPrompt.isBlank()) {
                fullMessages.add(Map.of("role", "system", "content", systemPrompt));
            }
            fullMessages.addAll(messages);

            Map<String, Object> body = new LinkedHashMap<>();
            body.put("model", aiConfig.getModel());
            body.put("messages", fullMessages);
            body.put("temperature", 0.7);
            body.put("max_tokens", maxTokens);

            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_JSON);
            headers.setBearerAuth(aiConfig.getApiKey());

            HttpEntity<Map<String, Object>> entity = new HttpEntity<>(body, headers);
            ResponseEntity<String> response = aiRestTemplate.postForEntity(
                    aiConfig.getBaseUrl() + "/chat/completions", entity, String.class
            );

            JsonNode root = objectMapper.readTree(response.getBody());
            return root.path("choices").path(0).path("message").path("content").asText("无响应");
        } catch (Exception e) {
            log.error("AI调用失败: {}", e.getMessage());
            return "AI服务暂时不可用，请稍后重试。";
        }
    }

    private boolean isBlankAnswer(String studentAnswer) {
        if (!StringUtils.hasText(studentAnswer)) {
            return true;
        }
        String normalized = studentAnswer
                .replace("&nbsp;", " ")
                .replace("<br>", " ")
                .replace("<br/>", " ")
                .replace("<br />", " ")
                .replaceAll("<[^>]+>", " ")
                .replaceAll("\\s+", "");
        return normalized.isEmpty();
    }
}
