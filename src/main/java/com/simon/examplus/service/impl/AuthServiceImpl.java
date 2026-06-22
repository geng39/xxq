package com.simon.examplus.service.impl;

import com.simon.examplus.common.ResultCode;
import com.simon.examplus.dto.ForgotPasswordRequest;
import com.simon.examplus.dto.LoginRequest;
import com.simon.examplus.dto.LoginResponse;
import com.simon.examplus.dto.RegisterRequest;
import com.simon.examplus.entity.SysUser;
import com.simon.examplus.exception.BusinessException;
import com.simon.examplus.mapper.SysUserMapper;
import com.simon.examplus.service.AuthService;
import com.simon.examplus.util.JwtUtil;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

/**
 * 认证服务实现
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class AuthServiceImpl implements AuthService {

    private final SysUserMapper userMapper;
    private final PasswordEncoder passwordEncoder;
    private final JwtUtil jwtUtil;

    @Value("${jwt.expiration:86400000}")
    private Long expiration;

    private static final String VALID_ROLES = "ADMIN,TEACHER,STUDENT";

    @Override
    public LoginResponse login(LoginRequest request) {
        SysUser user = userMapper.findByUsername(request.getUsername());
        if (user == null) {
            throw new BusinessException(ResultCode.USER_PASSWORD_ERROR);
        }
        if (!passwordEncoder.matches(request.getPassword(), user.getPassword())) {
            throw new BusinessException(ResultCode.USER_PASSWORD_ERROR);
        }
        if (user.getStatus() == 0) {
            throw new BusinessException(ResultCode.USER_DISABLED);
        }

        // 生成Token
        String token = jwtUtil.generateToken(user.getId(), user.getUsername(), user.getRole());
        String refreshToken = jwtUtil.generateRefreshToken(user.getId(), user.getUsername(), user.getRole());

        // 更新最后登录时间
        userMapper.updateLastLogin(user.getId());

        return LoginResponse.builder()
                .token(token)
                .refreshToken(refreshToken)
                .userId(user.getId())
                .username(user.getUsername())
                .realName(user.getRealName())
                .role(user.getRole())
                .avatar(user.getAvatar())
                .expiresIn(expiration / 1000)
                .build();
    }

    @Override
    @Transactional
    public void register(RegisterRequest request) {
        // 检查用户名是否已存在
        if (userMapper.findByUsername(request.getUsername()) != null) {
            throw new BusinessException(ResultCode.USER_ALREADY_EXISTS);
        }

        // 验证角色
        String role = request.getRole();
        if (role == null || !VALID_ROLES.contains(role)) {
            role = "STUDENT";
        }
        // 不允许通过注册接口创建ADMIN账号
        if ("ADMIN".equals(role)) {
            role = "STUDENT";
        }

        SysUser user = new SysUser();
        user.setUsername(request.getUsername());
        user.setPassword(passwordEncoder.encode(request.getPassword()));
        user.setRealName(request.getRealName());
        user.setEmail(request.getEmail());
        user.setRole(role);
        user.setStatus(1);

        userMapper.insert(user);
        log.info("新用户注册: {}, 角色: {}", request.getUsername(), role);
    }

    @Override
    public LoginResponse refreshToken(String refreshToken) {
        if (!jwtUtil.validateToken(refreshToken)) {
            throw new BusinessException(ResultCode.UNAUTHORIZED);
        }

        Long userId = jwtUtil.getUserId(refreshToken);
        String username = jwtUtil.getUsername(refreshToken);
        String role = jwtUtil.getRole(refreshToken);

        SysUser user = userMapper.selectById(userId);
        if (user == null || user.getStatus() == 0) {
            throw new BusinessException(ResultCode.UNAUTHORIZED);
        }

        String newToken = jwtUtil.generateToken(userId, username, role);
        String newRefreshToken = jwtUtil.generateRefreshToken(userId, username, role);

        return LoginResponse.builder()
                .token(newToken)
                .refreshToken(newRefreshToken)
                .userId(userId)
                .username(username)
                .realName(user.getRealName())
                .role(role)
                .avatar(user.getAvatar())
                .expiresIn(expiration / 1000)
                .build();
    }

    @Override
    public void logout(String token) {
        // Token 由客户端清除，服务端无需处理
    }

    @Override
    @Transactional
    public void forgotPassword(ForgotPasswordRequest request) {
        SysUser user = userMapper.findByUsername(request.getUsername());
        if (user == null) {
            throw new BusinessException(ResultCode.USER_NOT_FOUND);
        }
        if (user.getStatus() == 0) {
            throw new BusinessException(ResultCode.USER_DISABLED);
        }
        if (!StringUtils.hasText(user.getRealName()) || !user.getRealName().trim().equals(request.getRealName().trim())) {
            throw new BusinessException(ResultCode.PARAM_ERROR.getCode(), "用户名与真实姓名不匹配");
        }

        user.setPassword(passwordEncoder.encode(request.getNewPassword()));
        userMapper.updateById(user);
        log.info("用户通过忘记密码流程重置密码: {}", user.getUsername());
    }
}
