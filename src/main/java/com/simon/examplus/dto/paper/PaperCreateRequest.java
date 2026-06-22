package com.simon.examplus.dto.paper;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

import java.math.BigDecimal;
import java.util.List;

@Data
public class PaperCreateRequest {

    @NotBlank(message = "试卷标题不能为空")
    private String title;

    @NotBlank(message = "学科不能为空")
    private String subject;

    @NotNull(message = "考试时长不能为空")
    private Integer duration;

    private String description;

    @NotEmpty(message = "题目列表不能为空")
    private List<PaperQuestionItem> questions;

    @Data
    public static class PaperQuestionItem {
        private Long questionId;
        private BigDecimal score;
        private Integer sortOrder;
        private String section;
    }
}
