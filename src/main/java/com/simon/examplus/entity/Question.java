package com.simon.examplus.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * 题目实体
 */
@Data
@TableName("question")
public class Question {

    @TableId(type = IdType.AUTO)
    private Long id;

    /** 题目内容 */
    private String title;

    /**
     * 题型:
     * 1-单选 2-多选 3-判断 4-填空 5-简答
     */
    private Integer type;

    /** 学科 */
    private String subject;

    /**
     * 难度:
     * 1-容易 2-中等 3-困难
     */
    private Integer difficulty;

    /** 默认分值 */
    private BigDecimal score;

    /**
     * 选项列表 (JSON数组)，例如:
     * [{"key":"A","value":"选项内容"},...]
     */
    private String options;

    /** 正确答案 */
    private String answer;

    /** 解析 */
    private String explanation;

    /**
     * 来源:
     * 1-手动录入 2-AI生成
     */
    private Integer source;

    /** AI生成置信度 */
    private BigDecimal aiConfidence;

    /** 创建教师ID */
    private Long teacherId;

    /** 使用次数 */
    private Integer useCount;

    /** 正确率 */
    private BigDecimal correctRate;

    /** 审核状态: 0-待审核 1-通过 2-驳回 */
    private Integer reviewStatus;

    /** 审核人ID */
    private Long reviewerId;

    /** 审核时间 */
    private LocalDateTime reviewTime;

    /** 驳回原因 */
    private String rejectReason;

    @TableLogic
    private Integer deleted;

    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;

    @TableField(fill = FieldFill.INSERT_UPDATE)
    private LocalDateTime updateTime;

    /** 非DB字段：绑定知识点ID */
    @TableField(exist = false)
    private java.util.List<Long> knowledgePointIds;
}
