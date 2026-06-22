package com.simon.examplus.service;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.simon.examplus.dto.question.AiGenerateRequest;
import com.simon.examplus.dto.question.QuestionCreateRequest;
import com.simon.examplus.dto.question.QuestionQueryRequest;
import com.simon.examplus.entity.Question;

import java.util.List;

public interface QuestionService {

    Page<Question> pageQuestions(QuestionQueryRequest query);

    Question getById(Long id);

    Question create(QuestionCreateRequest request, Long teacherId);

    Question update(Long id, QuestionCreateRequest request, Long teacherId);

    void delete(Long id, Long teacherId);

    void batchDelete(List<Long> ids, Long teacherId);

    /** AI 生成题目并保存到题库 */
    List<Question> aiGenerate(AiGenerateRequest request, Long teacherId);

    /** 审核通过 */
    void reviewPass(Long id, Long reviewerId);

    /** 审核驳回 */
    void reviewReject(Long id, String rejectReason, Long reviewerId);

    /** 批量审核通过 */
    void batchReviewPass(List<Long> ids, Long reviewerId);

    /** 获取可用学科列表 */
    List<String> listSubjects(Long teacherId);
}
