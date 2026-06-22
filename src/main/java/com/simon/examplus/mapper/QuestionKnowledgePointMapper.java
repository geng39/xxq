package com.simon.examplus.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.simon.examplus.entity.QuestionKnowledgePoint;
import org.apache.ibatis.annotations.Delete;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

@Mapper
public interface QuestionKnowledgePointMapper extends BaseMapper<QuestionKnowledgePoint> {

    @Delete("DELETE FROM question_knowledge_point WHERE question_id = #{questionId}")
    int deleteByQuestionId(@Param("questionId") Long questionId);

    @Select("SELECT knowledge_point_id FROM question_knowledge_point WHERE question_id = #{questionId}")
    List<Long> selectKnowledgePointIdsByQuestionId(@Param("questionId") Long questionId);

    @Select("<script>SELECT question_id, knowledge_point_id FROM question_knowledge_point " +
            "WHERE question_id IN <foreach collection='ids' item='id' open='(' separator=',' close=')'>#{id}</foreach></script>")
    List<QuestionKnowledgePoint> selectByQuestionIds(@Param("ids") List<Long> ids);
}
