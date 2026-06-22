package com.simon.examplus.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.simon.examplus.entity.ClassStudent;
import com.simon.examplus.entity.SysUser;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

@Mapper
public interface ClassStudentMapper extends BaseMapper<ClassStudent> {

    @Select("SELECT u.* FROM sys_user u " +
            "INNER JOIN class_student cs ON cs.student_id = u.id " +
            "WHERE cs.class_id = #{classId} AND u.deleted = 0 " +
            "ORDER BY cs.join_time DESC")
    List<SysUser> selectStudentsByClassId(@Param("classId") Long classId);

    @Select("SELECT COUNT(*) FROM class_student WHERE class_id = #{classId}")
    int countByClassId(@Param("classId") Long classId);
}
