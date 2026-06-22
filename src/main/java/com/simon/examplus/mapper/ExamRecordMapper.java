package com.simon.examplus.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.simon.examplus.entity.ExamRecord;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

@Mapper
public interface ExamRecordMapper extends BaseMapper<ExamRecord> {

    @Select("SELECT * FROM exam_record WHERE exam_id = #{examId} AND student_id = #{studentId} AND deleted = 0 LIMIT 1")
    ExamRecord selectByExamAndStudent(@Param("examId") Long examId, @Param("studentId") Long studentId);

    @Select("SELECT * FROM exam_record WHERE exam_id = #{examId} AND deleted = 0")
    List<ExamRecord> selectByExamId(@Param("examId") Long examId);

    @Select("SELECT * FROM exam_record WHERE student_id = #{studentId} AND deleted = 0 ORDER BY create_time DESC")
    List<ExamRecord> selectByStudentId(@Param("studentId") Long studentId);
}
