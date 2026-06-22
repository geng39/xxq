package com.simon.examplus.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.simon.examplus.entity.AiQaMessage;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;
import java.util.List;

@Mapper
public interface AiQaMessageMapper extends BaseMapper<AiQaMessage> {
    @Select("SELECT * FROM ai_qa_message WHERE session_id = #{sessionId} ORDER BY id ASC")
    List<AiQaMessage> selectBySessionId(@Param("sessionId") Long sessionId);
}
