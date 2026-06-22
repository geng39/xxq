package com.simon.examplus.mapper;

import com.simon.examplus.dto.analysis.HighFrequencyErrorDTO;
import com.simon.examplus.dto.analysis.KnowledgeErrorRateDTO;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

@Mapper
public interface LearningAnalysisMapper {

    List<KnowledgeErrorRateDTO> selectKnowledgeErrorRates(@Param("examId") Long examId);

    List<HighFrequencyErrorDTO> selectHighFrequencyErrors(@Param("examId") Long examId, @Param("topN") int topN);
}
