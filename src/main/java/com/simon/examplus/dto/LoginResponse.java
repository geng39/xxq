package com.simon.examplus.dto;

import lombok.Builder;
import lombok.Data;

/**
 * 登录响应DTO
 */
@Data
@Builder
public class LoginResponse {

    private String token;
    private String refreshToken;
    private Long userId;
    private String username;
    private String realName;
    private String role;
    private String avatar;
    private Long expiresIn;
}
