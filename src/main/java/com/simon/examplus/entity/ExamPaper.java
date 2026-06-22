package com.simon.examplus.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@TableName("exam_paper")
public class ExamPaper {

    @TableId(type = IdType.AUTO)
    private Long id;

    private String title;
    private String subject;
    private BigDecimal totalScore;

    /** 考试时长(分钟) */
    private Integer duration;
    private String description;

    /** 组卷方式: 1-手动 2-遗传算法 */
    private Integer composeType;

    /** 生成模式: manual/ai */
    private String generateMode;

    /** 质量评分(0~100) */
    private BigDecimal qualityScore;

    /** 质量报告JSON */
    private String qualityReportJson;

    /** 组卷目标知识点(JSON数组) */
    private String knowledgePoints;

    private BigDecimal difficultyAvg;

    /** 状态: 0-草稿 1-已发布 */
    private Integer status;

    private Long teacherId;

    @TableLogic
    private Integer deleted;

    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;

    @TableField(fill = FieldFill.INSERT_UPDATE)
    private LocalDateTime updateTime;

    /** 非DB字段：题目列表 */
    @TableField(exist = false)
    private java.util.List<PaperQuestion> questions;
}
