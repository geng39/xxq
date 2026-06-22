package com.simon.examplus.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.simon.examplus.entity.MistakeBook;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import java.util.List;

@Mapper
public interface MistakeBookMapper extends BaseMapper<MistakeBook> {
    List<MistakeBook> selectWithQuestionByStudentId(@Param("studentId") Long studentId);
}
