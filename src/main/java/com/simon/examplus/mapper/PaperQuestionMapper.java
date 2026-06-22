package com.simon.examplus.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.simon.examplus.entity.PaperQuestion;
import org.apache.ibatis.annotations.Delete;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

@Mapper
public interface PaperQuestionMapper extends BaseMapper<PaperQuestion> {

    List<PaperQuestion> selectWithQuestionByPaperId(@Param("paperId") Long paperId);

    @Delete("DELETE FROM paper_question WHERE paper_id = #{paperId}")
    int deleteByPaperId(@Param("paperId") Long paperId);
}
