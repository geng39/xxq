package com.simon.examplus.controller;

import com.simon.examplus.common.PageResult;
import com.simon.examplus.common.Result;
import com.simon.examplus.dto.question.AiGenerateRequest;
import com.simon.examplus.dto.question.QuestionCreateRequest;
import com.simon.examplus.dto.question.QuestionQueryRequest;
import com.simon.examplus.entity.Question;
import com.simon.examplus.service.QuestionService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@Tag(name = "题库管理")
@RestController
@RequestMapping("/question")
@RequiredArgsConstructor
public class QuestionController {

    private final QuestionService questionService;

    @Operation(summary = "分页查询题目列表")
    @GetMapping("/page")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<PageResult<Question>> page(QuestionQueryRequest query,
                                             @AuthenticationPrincipal Long userId) {
        return Result.success(PageResult.of(questionService.pageQuestions(query)));
    }

    @Operation(summary = "获取题目详情")
    @GetMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<Question> getById(@PathVariable("id") Long id) {
        return Result.success(questionService.getById(id));
    }

    @Operation(summary = "新增题目")
    @PostMapping
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<Question> create(@Valid @RequestBody QuestionCreateRequest request,
                                   @AuthenticationPrincipal Long userId) {
        return Result.success(questionService.create(request, userId));
    }

    @Operation(summary = "修改题目")
    @PutMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<Question> update(@PathVariable("id") Long id,
                                   @Valid @RequestBody QuestionCreateRequest request,
                                   @AuthenticationPrincipal Long userId) {
        return Result.success(questionService.update(id, request, userId));
    }

    @Operation(summary = "删除题目")
    @DeleteMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<Void> delete(@PathVariable("id") Long id,
                               @AuthenticationPrincipal Long userId) {
        questionService.delete(id, userId);
        return Result.success();
    }

    @Operation(summary = "批量删除题目")
    @DeleteMapping("/batch")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<Void> batchDelete(@RequestBody List<Long> ids,
                                    @AuthenticationPrincipal Long userId) {
        questionService.batchDelete(ids, userId);
        return Result.success();
    }

    @Operation(summary = "AI智能生成题目")
    @PostMapping("/ai-generate")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<List<Question>> aiGenerate(@Valid @RequestBody AiGenerateRequest request,
                                             @AuthenticationPrincipal Long userId) {
        return Result.success(questionService.aiGenerate(request, userId));
    }

    @Operation(summary = "审核通过")
    @PutMapping("/{id}/review/pass")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<Void> reviewPass(@PathVariable("id") Long id,
                                   @AuthenticationPrincipal Long userId) {
        questionService.reviewPass(id, userId);
        return Result.success();
    }

    @Operation(summary = "审核驳回")
    @PutMapping("/{id}/review/reject")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<Void> reviewReject(@PathVariable("id") Long id,
                                     @RequestParam("reason") String reason,
                                     @AuthenticationPrincipal Long userId) {
        questionService.reviewReject(id, reason, userId);
        return Result.success();
    }

    @Operation(summary = "批量审核通过")
    @PostMapping("/review/batch-pass")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<Void> batchReviewPass(@RequestBody List<Long> ids,
                                        @AuthenticationPrincipal Long userId) {
        questionService.batchReviewPass(ids, userId);
        return Result.success();
    }

    @Operation(summary = "获取学科列表")
    @GetMapping("/subjects")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<List<String>> listSubjects(@AuthenticationPrincipal Long userId) {
        return Result.success(questionService.listSubjects(userId));
    }
}
