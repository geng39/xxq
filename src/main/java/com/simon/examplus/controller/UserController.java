package com.simon.examplus.controller;

import com.simon.examplus.common.PageResult;
import com.simon.examplus.common.Result;
import com.simon.examplus.dto.CreateUserRequest;
import com.simon.examplus.dto.UpdateUserRequest;
import com.simon.examplus.entity.SysUser;
import com.simon.examplus.service.UserService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.validation.annotation.Validated;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

/**
 * 用户控制器
 */
@Tag(name = "用户管理", description = "用户信息CRUD")
@RestController
@RequestMapping("/user")
@RequiredArgsConstructor
public class UserController {

    private final UserService userService;

    @Operation(summary = "获取当前用户信息")
    @GetMapping("/info")
    public Result<SysUser> getCurrentUser(@AuthenticationPrincipal Long userId) {
        return Result.success(userService.getCurrentUser(userId));
    }

    @Operation(summary = "更新用户信息")
    @PutMapping("/info")
    public Result<Void> updateUser(@AuthenticationPrincipal Long userId,
                                   @RequestBody UpdateUserRequest request) {
        userService.updateUser(userId, request);
        return Result.success();
    }

    @Operation(summary = "修改密码")
    @PutMapping("/password")
    public Result<Void> changePassword(@AuthenticationPrincipal Long userId,
                                       @RequestBody ChangePasswordRequest request) {
        userService.changePassword(userId, request.getOldPassword(), request.getNewPassword());
        return Result.success("密码修改成功", null);
    }

    @Operation(summary = "查询学生列表（教师/管理员可用）")
    @GetMapping("/students")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<PageResult<SysUser>> listStudents(
            @RequestParam(name = "current", defaultValue = "1") int current,
            @RequestParam(name = "size", defaultValue = "500") int size,
            @RequestParam(name = "keyword", required = false) String keyword) {
        return Result.success(PageResult.of(userService.pageUsers(current, size, keyword, "STUDENT")));
    }

    // ========== 管理员接口 ==========

    @Operation(summary = "创建用户")
    @PostMapping
    @PreAuthorize("hasRole('ADMIN')")
    public Result<Void> createUser(@Validated @RequestBody CreateUserRequest request) {
        userService.createUser(request);
        return Result.success("用户创建成功", null);
    }

    @Operation(summary = "分页查询用户列表")
    @GetMapping("/list")
    @PreAuthorize("hasRole('ADMIN')")
    public Result<PageResult<SysUser>> listUsers(
            @RequestParam(name = "current", defaultValue = "1") int current,
            @RequestParam(name = "size", defaultValue = "10") int size,
            @RequestParam(name = "keyword", required = false) String keyword,
            @RequestParam(name = "role", required = false) String role) {
        return Result.success(PageResult.of(userService.pageUsers(current, size, keyword, role)));
    }

    @Operation(summary = "更新用户状态")
    @PutMapping("/{userId}/status/{status}")
    @PreAuthorize("hasRole('ADMIN')")
    public Result<Void> updateStatus(@PathVariable("userId") Long userId, @PathVariable("status") Integer status) {
        userService.updateStatus(userId, status);
        return Result.success();
    }

    @Operation(summary = "重置用户密码")
    @PutMapping("/{userId}/reset-password")
    @PreAuthorize("hasRole('ADMIN')")
    public Result<Void> resetPassword(@PathVariable("userId") Long userId,
                                      @RequestBody ResetPasswordRequest request) {
        userService.resetPassword(userId, request.getNewPassword());
        return Result.success("密码重置成功", null);
    }

    // ========== 内部DTO ==========

    @Data
    static class ChangePasswordRequest {
        private String oldPassword;
        private String newPassword;
    }

    @Data
    static class ResetPasswordRequest {
        private String newPassword;
    }
}
