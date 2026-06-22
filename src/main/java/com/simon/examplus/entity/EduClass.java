package com.simon.examplus.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("edu_class")
public class EduClass {

    @TableId(type = IdType.AUTO)
    private Long id;

    private String className;
    private String classCode;
    private Long teacherId;
    private String grade;
    private String description;
    private Integer studentCount;

    @TableLogic
    private Integer deleted;

    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;

    @TableField(fill = FieldFill.INSERT_UPDATE)
    private LocalDateTime updateTime;

    /** 非DB字段：学生列表 */
    @TableField(exist = false)
    private java.util.List<SysUser> students;
}
