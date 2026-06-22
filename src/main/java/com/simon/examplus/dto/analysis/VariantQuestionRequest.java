package com.simon.examplus.dto.analysis;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class VariantQuestionRequest {

    @NotNull(message = "知识点ID不能为空")
    private Long knowledgePointId;

    @NotBlank(message = "知识点名称不能为空")
    private String knowledgePointName;

    @NotBlank(message = "学科不能为空")
    private String subject;

    @NotNull(message = "题型不能为空")
    private Integer type;

    @NotNull(message = "难度不能为空")
    private Integer difficulty;

    @Min(value = 1, message = "至少生成1题")
    @Max(value = 5, message = "最多生成5题")
    private Integer count = 3;

    private Double errorRate;
}
