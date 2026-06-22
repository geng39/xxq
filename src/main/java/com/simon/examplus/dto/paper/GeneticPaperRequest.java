package com.simon.examplus.dto.paper;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

@Data
public class GeneticPaperRequest {

    @NotBlank(message = "试卷标题不能为空")
    private String title;

    @NotBlank(message = "学科不能为空")
    private String subject;

    @NotNull(message = "题型要求不能为空")
    /** key=题型(1-5), value=数量 */
    private Map<Integer, Integer> typeRequirements;

    /** 每道题的分值配置，key=题型，value=分值 */
    private Map<Integer, BigDecimal> scorePerType;

    /** 目标平均难度 1.0-3.0 */
    private double targetDifficulty = 2.0;

    /** 考试时长(分钟) */
    @NotNull(message = "考试时长不能为空")
    private Integer duration;

    private String description;

    /** 知识点列表（可选），用于按知识点约束组卷 */
    private List<String> knowledgePoints;
}
