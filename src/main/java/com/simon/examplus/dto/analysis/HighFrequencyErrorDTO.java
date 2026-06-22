package com.simon.examplus.dto.analysis;

import lombok.Data;

import java.util.List;

@Data
public class HighFrequencyErrorDTO {
    private Long questionId;
    private String title;
    private Integer type;
    private Integer difficulty;
    private String subject;
    private String options;
    private String answer;
    private String explanation;
    private Integer totalAttempts;
    private Integer errorCount;
    private Double errorRate;
    private List<String> knowledgePointNames;
}
