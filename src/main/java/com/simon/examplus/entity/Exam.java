package com.simon.examplus.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.time.LocalDateTime;
import java.util.List;

@Data
@TableName("exam")
public class Exam {

    @TableId(type = IdType.AUTO)
    private Long id;

    private String title;
    private Long paperId;
    private Long classId;
    private Long teacherId;

    private LocalDateTime startTime;
    private LocalDateTime endTime;
    private Integer duration;

    /** 状态: 0-未开始 1-进行中 2-已结束 */
    private Integer status;

    private Integer antiCheat;
    private Integer shuffleQuestion;
    private Integer shuffleOption;
    private String description;

    /** 参考范围：class/import */
    private String scopeType;

    @TableLogic
    private Integer deleted;

    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;

    @TableField(fill = FieldFill.INSERT_UPDATE)
    private LocalDateTime updateTime;

    /** 非DB字段 */
    @TableField(exist = false)
    private ExamPaper paper;

    /** 非DB字段，按名单导入时用于回填学生 */
    @TableField(exist = false)
    private List<Long> studentIds;
}
