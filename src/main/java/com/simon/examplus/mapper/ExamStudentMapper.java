package com.simon.examplus.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.simon.examplus.entity.ExamStudent;
import org.apache.ibatis.annotations.Delete;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

@Mapper
public interface ExamStudentMapper extends BaseMapper<ExamStudent> {

    @Delete("DELETE FROM exam_student WHERE exam_id = #{examId}")
    int deleteByExamId(@Param("examId") Long examId);

    @Select("SELECT * FROM exam_student WHERE exam_id = #{examId}")
    List<ExamStudent> selectByExamId(@Param("examId") Long examId);

    @Select("SELECT COUNT(1) FROM exam_student WHERE exam_id = #{examId} AND student_id = #{studentId}")
    long countByExamAndStudent(@Param("examId") Long examId, @Param("studentId") Long studentId);
}
