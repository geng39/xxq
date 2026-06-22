package com.simon.examplus.dto.clazz;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class ClassCreateRequest {

    @NotBlank(message = "班级名称不能为空")
    private String className;

    /** 班级代码，不填则自动生成 */
    private String classCode;

    private String grade;
    private String description;
}
