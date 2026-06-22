package com.simon.examplus.dto.question;

import lombok.Data;

@Data
public class QuestionQueryRequest {
    private String keyword;
    private String subject;
    private Integer type;
    private Integer difficulty;
    private Integer source;
    /** 审核状态: 0-待审核 1-通过 2-驳回 */
    private Integer reviewStatus;
    /** 按知识点筛选 */
    private Long knowledgePointId;
    private Long teacherId;
    private Integer current = 1;
    private Integer size = 10;
}
