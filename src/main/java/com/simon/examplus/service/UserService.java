package com.simon.examplus.service;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.simon.examplus.dto.CreateUserRequest;
import com.simon.examplus.dto.UpdateUserRequest;
import com.simon.examplus.entity.SysUser;

/**
 * 用户服务接口
 */
public interface UserService {

    /**
     * 获取当前登录用户信息
     */
    SysUser getCurrentUser(Long userId);

    /**
     * 更新用户信息
     */
    void updateUser(Long userId, UpdateUserRequest request);

    /**
     * 修改密码
     */
    void changePassword(Long userId, String oldPassword, String newPassword);

    /**
     * 创建用户 (管理员)
     */
    void createUser(CreateUserRequest request);

    /**
     * 分页查询用户列表 (管理员)
     */
    Page<SysUser> pageUsers(int current, int size, String keyword, String role);

    /**
     * 更新用户状态
     */
    void updateStatus(Long userId, Integer status);

    /**
     * 重置密码 (管理员)
     */
    void resetPassword(Long userId, String newPassword);
}
