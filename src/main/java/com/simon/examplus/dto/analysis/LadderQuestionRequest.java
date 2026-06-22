package com.simon.examplus.dto.analysis;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class LadderQuestionRequest {

    @NotNull(message = "知识点ID不能为空")
    private Long knowledgePointId;

    @NotBlank(message = "知识点名称不能为空")
    private String knowledgePointName;

    @NotBlank(message = "学科不能为空")
    private String subject;

    @NotNull(message = "题型不能为空")
    private Integer type;

    @Min(value = 1, message = "每档至少1题")
    @Max(value = 3, message = "每档最多3题")
    private Integer countPerLevel = 2;
}
