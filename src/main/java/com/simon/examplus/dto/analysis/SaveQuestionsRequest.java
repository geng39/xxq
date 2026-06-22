package com.simon.examplus.dto.analysis;

import jakarta.validation.constraints.NotEmpty;
import lombok.Data;

import java.util.List;

@Data
public class SaveQuestionsRequest {

    @NotEmpty(message = "题目列表不能为空")
    private List<PreviewQuestion> questions;

    @Data
    public static class PreviewQuestion {
        private String title;
        private Integer type;
        private String subject;
        private Integer difficulty;
        private String options;
        private String answer;
        private String explanation;
        private Long knowledgePointId;
    }
}
