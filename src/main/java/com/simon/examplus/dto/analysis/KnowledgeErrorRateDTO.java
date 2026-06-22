package com.simon.examplus.dto.analysis;

import lombok.Data;

@Data
public class KnowledgeErrorRateDTO {
    private Long knowledgePointId;
    private String knowledgePointName;
    private String subject;
    private Integer totalAnswers;
    private Integer errorCount;
    private Double errorRate;
    private Integer studentCount;
}
