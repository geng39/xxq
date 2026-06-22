package com.simon.examplus.service;

import com.simon.examplus.dto.analysis.*;
import com.simon.examplus.entity.Question;

import java.util.List;

public interface LearningAnalysisService {

    List<KnowledgeErrorRateDTO> getKnowledgeErrorRates(Long examId);

    List<HighFrequencyErrorDTO> getHighFrequencyErrors(Long examId, int topN);

    List<Question> generateVariantQuestions(VariantQuestionRequest req);

    List<Question> generateLadderQuestions(LadderQuestionRequest req);

    List<Long> savePreviewQuestions(List<SaveQuestionsRequest.PreviewQuestion> questions, Long teacherId);
}
