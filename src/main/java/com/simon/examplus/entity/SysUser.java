package com.simon.examplus.entity;

import com.baomidou.mybatisplus.annotation.*;
import com.fasterxml.jackson.annotation.JsonIgnore;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * 系统用户实体
 */
@Data
@TableName("sys_user")
public class SysUser {

    @TableId(type = IdType.AUTO)
    private Long id;

    private String username;

    @JsonIgnore
    private String password;

    private String realName;

    private String email;

    private String phone;

    private String avatar;

    /** 性别 0-未知 1-男 2-女 */
    private Integer gender;

    /** 角色: ADMIN/TEACHER/STUDENT */
    private String role;

    /** 状态 0-禁用 1-正常 */
    private Integer status;

    private LocalDateTime lastLogin;

    @TableLogic
    private Integer deleted;

    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;

    @TableField(fill = FieldFill.INSERT_UPDATE)
    private LocalDateTime updateTime;
}
