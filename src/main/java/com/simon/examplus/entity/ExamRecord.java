package com.simon.examplus.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@TableName("exam_record")
public class ExamRecord {

    @TableId(type = IdType.AUTO)
    private Long id;

    private Long examId;
    private Long studentId;
    private Long paperId;

    private LocalDateTime startTime;
    private LocalDateTime submitTime;

    /** 状态: 0-未开始 1-答题中 2-已提交 3-已批改 */
    private Integer status;

    private BigDecimal score;
    private BigDecimal objectiveScore;
    private BigDecimal subjectiveScore;

    private Integer cheatCount;
    private String ipAddress;

    @TableLogic
    private Integer deleted;

    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;

    @TableField(fill = FieldFill.INSERT_UPDATE)
    private LocalDateTime updateTime;

    @TableField(exist = false)
    private SysUser student;
    @TableField(exist = false)
    private Exam exam;
    @TableField(exist = false)
    private java.util.List<ExamAnswerDetail> answerDetails;
}
