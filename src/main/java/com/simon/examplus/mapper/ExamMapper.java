package com.simon.examplus.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.simon.examplus.entity.Exam;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;
import org.apache.ibatis.annotations.Update;

import java.util.List;

@Mapper
public interface ExamMapper extends BaseMapper<Exam> {

    @Select("""
        SELECT e.*, ep.title as paper_title, ep.total_score, ep.subject as paper_subject
        FROM exam e
        LEFT JOIN exam_paper ep ON e.paper_id = ep.id
        WHERE e.deleted = 0 AND e.teacher_id = #{teacherId}
        ORDER BY e.create_time DESC
        """)
    List<Exam> selectByTeacherId(@Param("teacherId") Long teacherId);

    @Select("""
        SELECT e.*, ep.title as paper_title, ep.total_score, ep.subject as paper_subject
        FROM exam e
        LEFT JOIN exam_paper ep ON e.paper_id = ep.id
        WHERE e.deleted = 0
        ORDER BY e.create_time DESC
        """)
    List<Exam> selectAllForAdmin();

    /** 查询学生可参加的考试（未结束，支持按班级/按名单） */
    @Select("""
        SELECT e.*, ep.title as paper_title, ep.total_score, ep.subject as paper_subject,
               er.status as record_status, er.score as my_score
        FROM exam e
        LEFT JOIN exam_paper ep ON e.paper_id = ep.id
        LEFT JOIN exam_record er ON er.exam_id = e.id AND er.student_id = #{studentId} AND er.deleted = 0
        WHERE e.deleted = 0
          AND e.status IN (0, 1)
          AND (
               (e.scope_type = 'class' AND EXISTS (
                   SELECT 1 FROM class_student cs
                   WHERE cs.class_id = e.class_id AND cs.student_id = #{studentId}
               ))
               OR
               (e.scope_type = 'import' AND EXISTS (
                   SELECT 1 FROM exam_student es
                   WHERE es.exam_id = e.id AND es.student_id = #{studentId}
               ))
          )
        ORDER BY e.start_time DESC
        """)
    List<Exam> selectAvailableForStudent(@Param("studentId") Long studentId);

    @Update("UPDATE exam SET status = #{status} WHERE id = #{id}")
    int updateStatus(@Param("id") Long id, @Param("status") Integer status);
}
