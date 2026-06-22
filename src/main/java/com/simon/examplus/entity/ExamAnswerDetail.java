package com.simon.examplus.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@TableName("exam_answer_detail")
public class ExamAnswerDetail {

    @TableId(type = IdType.AUTO)
    private Long id;

    private Long recordId;
    private Long questionId;
    private String studentAnswer;
    private BigDecimal score;

    /** 0-错误 1-正确 2-部分正确 */
    private Integer isCorrect;

    private String aiComment;
    private String teacherComment;

    /** 0-未批改 1-AI批改 2-教师批改 */
    private Integer gradingStatus;

    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;

    @TableField(fill = FieldFill.INSERT_UPDATE)
    private LocalDateTime updateTime;

    @TableField(exist = false)
    private Question question;
}
