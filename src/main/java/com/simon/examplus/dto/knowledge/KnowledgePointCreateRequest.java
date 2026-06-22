package com.simon.examplus.dto.knowledge;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class KnowledgePointCreateRequest {

    @NotBlank(message = "学科不能为空")
    private String subject;

    @NotBlank(message = "知识点名称不能为空")
    private String name;

    private String description;

    /** 状态: 1-启用 0-停用 */
    private Integer status = 1;
}
