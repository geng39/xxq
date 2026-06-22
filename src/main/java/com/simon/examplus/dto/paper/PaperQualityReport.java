package com.simon.examplus.dto.paper;

import lombok.Data;

import java.math.BigDecimal;
import java.util.Map;

@Data
public class PaperQualityReport {

    private Long paperId;

    /** 实际总分 */
    private BigDecimal totalScore;

    /** 平均难度 */
    private BigDecimal avgDifficulty;

    /** 难度分布: 1/2/3 -> count */
    private Map<Integer, Integer> difficultyDistribution;

    /** 题型分布: type -> count */
    private Map<Integer, Integer> typeDistribution;

    /** 题型分值分布: type -> score */
    private Map<Integer, BigDecimal> typeScoreDistribution;

    /** 覆盖学科数（当前版本用学科覆盖，后续可替换为知识点覆盖） */
    private Integer subjectCoverage;

    /** 知识点覆盖率(0~1)，基于请求知识点约束计算 */
    private BigDecimal knowledgeCoverage;

    /** 重复率(0~1)：同题目重复数量 / 总题目数 */
    private BigDecimal duplicateRate;

    /** 综合质量评分(0~100) */
    private BigDecimal qualityScore;
}
