package com.simon.examplus.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

@Data
@TableName("question_knowledge_point")
public class QuestionKnowledgePoint {

    @TableId(type = IdType.AUTO)
    private Long id;

    private Long questionId;

    private Long knowledgePointId;
}
