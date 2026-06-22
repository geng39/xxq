package com.simon.examplus.service;

import com.simon.examplus.dto.LoginRequest;
import com.simon.examplus.dto.LoginResponse;
import com.simon.examplus.dto.RegisterRequest;
import com.simon.examplus.dto.ForgotPasswordRequest;

/**
 * 认证服务接口
 */
public interface AuthService {

    /**
     * 用户登录
     */
    LoginResponse login(LoginRequest request);

    /**
     * 用户注册
     */
    void register(RegisterRequest request);

    /**
     * 刷新Token
     */
    LoginResponse refreshToken(String refreshToken);

    /**
     * 登出 (将Token加入黑名单)
     */
    void logout(String token);

    /**
     * 忘记密码（模拟身份校验后真实重置）
     */
    void forgotPassword(ForgotPasswordRequest request);
}
