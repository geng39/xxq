package com.simon.examplus.controller;

import com.simon.examplus.common.Result;
import com.simon.examplus.dto.analysis.*;
import com.simon.examplus.entity.Question;
import com.simon.examplus.service.LearningAnalysisService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@Tag(name = "学情分析")
@RestController
@RequestMapping("/analysis")
@RequiredArgsConstructor
public class LearningAnalysisController {

    private final LearningAnalysisService analysisService;

    @Operation(summary = "获取考试知识点错误率分析")
    @GetMapping("/exam/{examId}/knowledge-error-rate")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<List<KnowledgeErrorRateDTO>> knowledgeErrorRate(@PathVariable("examId") Long examId) {
        return Result.success(analysisService.getKnowledgeErrorRates(examId));
    }

    @Operation(summary = "获取高频错题列表")
    @GetMapping("/exam/{examId}/high-frequency-errors")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<List<HighFrequencyErrorDTO>> highFrequencyErrors(
            @PathVariable("examId") Long examId,
            @RequestParam(name = "topN", defaultValue = "10") int topN) {
        return Result.success(analysisService.getHighFrequencyErrors(examId, topN));
    }

    @Operation(summary = "生成变式题（预览，不入库）")
    @PostMapping("/generate-variant")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<List<Question>> generateVariant(@Valid @RequestBody VariantQuestionRequest req) {
        return Result.success(analysisService.generateVariantQuestions(req));
    }

    @Operation(summary = "生成分层题（从易到难，预览，不入库）")
    @PostMapping("/generate-ladder")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<List<Question>> generateLadder(@Valid @RequestBody LadderQuestionRequest req) {
        return Result.success(analysisService.generateLadderQuestions(req));
    }

    @Operation(summary = "保存AI预览题目入题库，返回题目ID列表")
    @PostMapping("/save-questions")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<List<Long>> saveQuestions(@Valid @RequestBody SaveQuestionsRequest req,
                                            @AuthenticationPrincipal Long userId) {
        return Result.success(analysisService.savePreviewQuestions(req.getQuestions(), userId));
    }
}
