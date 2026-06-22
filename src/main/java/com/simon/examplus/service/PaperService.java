package com.simon.examplus.service;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.simon.examplus.dto.paper.GeneticPaperRequest;
import com.simon.examplus.dto.paper.PaperCreateRequest;
import com.simon.examplus.dto.paper.PaperQualityReport;
import com.simon.examplus.dto.paper.ReplaceQuestionRequest;
import com.simon.examplus.entity.ExamPaper;

public interface PaperService {

    Page<ExamPaper> page(int current, int size, String title, String subject, Integer status, Long teacherId);

    ExamPaper getDetail(Long id);

    ExamPaper create(PaperCreateRequest req, Long teacherId);

    ExamPaper geneticCreate(GeneticPaperRequest req, Long teacherId);

    ExamPaper update(Long id, PaperCreateRequest req, Long teacherId);

    void delete(Long id, Long teacherId);

    void publish(Long id, Long teacherId);

    PaperQualityReport qualityReport(Long id, Long teacherId);

    ExamPaper replaceQuestion(Long id, ReplaceQuestionRequest req, Long teacherId);

    byte[] exportPaper(Long id, Long teacherId, boolean includeAnswer);
}
