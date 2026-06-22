package com.simon.examplus.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.time.LocalDateTime;

@Data
@TableName("ai_qa_message")
public class AiQaMessage {
    @TableId(type = IdType.AUTO)
    private Long id;
    private Long sessionId;
    /** user / assistant */
    private String role;
    private String content;
    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;
}
