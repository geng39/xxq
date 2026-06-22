package com.simon.examplus.dto.paper;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class ReplaceQuestionRequest {

    @NotNull(message = "原题目ID不能为空")
    private Long questionId;

    /** 可选：指定目标难度，不传则沿用原题难度 */
    private Integer targetDifficulty;
}
