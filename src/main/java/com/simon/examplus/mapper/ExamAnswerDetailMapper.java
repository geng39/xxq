package com.simon.examplus.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.simon.examplus.entity.ExamAnswerDetail;
import org.apache.ibatis.annotations.Delete;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

@Mapper
public interface ExamAnswerDetailMapper extends BaseMapper<ExamAnswerDetail> {

    List<ExamAnswerDetail> selectWithQuestionByRecordId(@Param("recordId") Long recordId);

    @Select("SELECT * FROM exam_answer_detail WHERE record_id = #{recordId} AND question_id = #{questionId} LIMIT 1")
    ExamAnswerDetail selectByRecordAndQuestion(@Param("recordId") Long recordId, @Param("questionId") Long questionId);

    @Delete("DELETE FROM exam_answer_detail WHERE record_id = #{recordId}")
    int deleteByRecordId(@Param("recordId") Long recordId);
}
