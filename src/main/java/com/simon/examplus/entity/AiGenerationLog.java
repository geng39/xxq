package com.simon.examplus.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("ai_generation_log")
public class AiGenerationLog {

    @TableId(type = IdType.AUTO)
    private Long id;

    /** 类型: question/grading/qa */
    private String type;

    /** 使用模型 */
    private String model;

    /** 请求参数快照 */
    private String params;

    /** 原始提示词 */
    private String prompt;

    /** 状态: 1-成功 0-失败 */
    private Integer status;

    /** 错误信息 */
    private String errorMsg;

    /** 操作教师ID */
    private Long teacherId;

    @TableField("create_time")
    private LocalDateTime createTime;
}
