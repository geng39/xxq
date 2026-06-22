package com.simon.examplus.common;

import lombok.Getter;

/**
 * 响应状态码枚举
 */
@Getter
public enum ResultCode {

    SUCCESS(200, "操作成功"),
    ERROR(500, "系统内部错误"),
    PARAM_ERROR(400, "请求参数错误"),
    UNAUTHORIZED(401, "未登录或Token已过期"),
    FORBIDDEN(403, "无权限访问"),
    NOT_FOUND(404, "资源不存在"),
    METHOD_NOT_ALLOWED(405, "请求方法不允许"),

    // 用户相关
    USER_NOT_FOUND(1001, "用户不存在"),
    USER_PASSWORD_ERROR(1002, "用户名或密码错误"),
    USER_DISABLED(1003, "账号已被禁用"),
    USER_ALREADY_EXISTS(1004, "用户名已存在"),
    USER_OLD_PASSWORD_ERROR(1005, "原密码错误"),

    // 考试相关
    EXAM_NOT_FOUND(2001, "考试不存在"),
    EXAM_NOT_STARTED(2002, "考试尚未开始"),
    EXAM_ENDED(2003, "考试已结束"),
    EXAM_ALREADY_SUBMITTED(2004, "已提交答卷"),
    EXAM_RECORD_NOT_FOUND(2005, "答卷记录不存在"),

    // 题目相关
    QUESTION_NOT_FOUND(3001, "题目不存在"),

    // 试卷相关
    PAPER_NOT_FOUND(4001, "试卷不存在"),

    // AI相关
    AI_GENERATE_ERROR(5001, "AI生成失败，请稍后重试"),
    AI_GRADING_ERROR(5002, "AI批改失败");

    private final Integer code;
    private final String message;

    ResultCode(Integer code, String message) {
        this.code = code;
        this.message = message;
    }
}
