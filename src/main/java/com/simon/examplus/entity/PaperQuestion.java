package com.simon.examplus.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.math.BigDecimal;

@Data
@TableName("paper_question")
public class PaperQuestion {

    @TableId(type = IdType.AUTO)
    private Long id;

    private Long paperId;
    private Long questionId;
    private BigDecimal score;
    private Integer sortOrder;
    private String section;

    /** 非DB字段：题目详情 */
    @TableField(exist = false)
    private Question question;
}
