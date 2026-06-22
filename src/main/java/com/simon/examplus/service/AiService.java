package com.simon.examplus.service;

import java.util.List;
import java.util.Map;

public interface AiService {
    /** 批改主观题答案 */
    AiGradeResult gradeSubjectiveAnswer(String questionTitle, String correctAnswer,
                                         String studentAnswer, double maxScore);
    /** 多轮对话 */
    String chat(List<Map<String, String>> messages, String systemPrompt);
    /** 生成题目 (返回JSON字符串) */
    String generateQuestionsRaw(String subject, String knowledgePoints, int type, int difficulty, int count,
                                String extraRequirement);

    record AiGradeResult(double score, String comment) {}
}
