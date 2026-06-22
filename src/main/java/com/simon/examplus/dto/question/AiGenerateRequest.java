package com.simon.examplus.dto.question;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class AiGenerateRequest {

    @NotBlank(message = "学科不能为空")
    private String subject;

    /** 知识点描述，例如"二次函数、反比例函数" */
    @NotBlank(message = "知识点不能为空")
    private String knowledgePoints;

    /** 题型: 1-单选 2-多选 3-判断 4-填空 5-简答 */
    @NotNull(message = "题型不能为空")
    private Integer type;

    /** 难度: 1-容易 2-中等 3-困难 */
    @NotNull(message = "难度不能为空")
    private Integer difficulty;

    /** 生成数量 1-10 */
    @Min(value = 1, message = "至少生成1题")
    @Max(value = 10, message = "最多生成10题")
    private Integer count = 3;

    /** 额外要求（可选） */
    private String extraRequirement;
}
