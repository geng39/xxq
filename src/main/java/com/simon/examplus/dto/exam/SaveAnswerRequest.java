package com.simon.examplus.dto.exam;

import lombok.Data;

import java.util.Map;

/**
 * 保存答案请求
 * answers: key=questionId, value=学生答案
 */
@Data
public class SaveAnswerRequest {
    private Long recordId;
    /** key=questionId, value=答案内容 */
    private Map<Long, String> answers;
}
