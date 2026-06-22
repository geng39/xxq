package com.simon.examplus.dto.question;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

import java.math.BigDecimal;

@Data
public class QuestionCreateRequest {

    @NotBlank(message = "题目内容不能为空")
    private String title;

    @NotNull(message = "题型不能为空")
    private Integer type;

    @NotBlank(message = "学科不能为空")
    private String subject;

    @NotNull(message = "难度不能为空")
    private Integer difficulty;

    private BigDecimal score = BigDecimal.valueOf(5);

    /** JSON数组字符串: [{"key":"A","value":"..."}] */
    private String options;

    @NotBlank(message = "答案不能为空")
    private String answer;

    private String explanation;

    /** 绑定知识点ID列表 */
    private java.util.List<Long> knowledgePointIds;
}
