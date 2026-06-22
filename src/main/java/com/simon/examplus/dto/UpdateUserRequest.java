package com.simon.examplus.dto;

import lombok.Data;

/**
 * 更新用户信息DTO
 */
@Data
public class UpdateUserRequest {

    private String realName;
    private String email;
    private String phone;
    private String avatar;
    private Integer gender;
}
