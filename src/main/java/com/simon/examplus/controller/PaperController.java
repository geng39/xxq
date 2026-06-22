package com.simon.examplus.controller;

import com.simon.examplus.common.PageResult;
import com.simon.examplus.common.Result;
import com.simon.examplus.dto.paper.GeneticPaperRequest;
import com.simon.examplus.dto.paper.PaperCreateRequest;
import com.simon.examplus.dto.paper.PaperQualityReport;
import com.simon.examplus.dto.paper.ReplaceQuestionRequest;
import com.simon.examplus.entity.ExamPaper;
import com.simon.examplus.service.PaperService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ContentDisposition;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.nio.charset.StandardCharsets;

@Tag(name = "试卷管理")
@RestController
@RequestMapping("/paper")
@RequiredArgsConstructor
public class PaperController {

    private final PaperService paperService;

    @Operation(summary = "分页查询试卷")
    @GetMapping("/page")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<PageResult<ExamPaper>> page(
            @RequestParam(name = "page", defaultValue = "1") int page,
            @RequestParam(name = "size", defaultValue = "10") int size,
            @RequestParam(name = "title", required = false) String title,
            @RequestParam(name = "subject", required = false) String subject,
            @RequestParam(name = "status", required = false) Integer status,
            @AuthenticationPrincipal Long userId) {
        return Result.success(PageResult.of(paperService.page(page, size, title, subject, status, userId)));
    }

    @Operation(summary = "获取试卷详情（含题目）")
    @GetMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<ExamPaper> getDetail(@PathVariable("id") Long id) {
        return Result.success(paperService.getDetail(id));
    }

    @Operation(summary = "手动创建试卷")
    @PostMapping
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<ExamPaper> create(@Valid @RequestBody PaperCreateRequest req,
                                    @AuthenticationPrincipal Long userId) {
        return Result.success(paperService.create(req, userId));
    }

    @Operation(summary = "遗传算法智能组卷")
    @PostMapping("/genetic")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<ExamPaper> geneticCreate(@Valid @RequestBody GeneticPaperRequest req,
                                           @AuthenticationPrincipal Long userId) {
        return Result.success(paperService.geneticCreate(req, userId));
    }

    @Operation(summary = "修改试卷")
    @PutMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<ExamPaper> update(@PathVariable("id") Long id,
                                    @Valid @RequestBody PaperCreateRequest req,
                                    @AuthenticationPrincipal Long userId) {
        return Result.success(paperService.update(id, req, userId));
    }

    @Operation(summary = "删除试卷")
    @DeleteMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<Void> delete(@PathVariable("id") Long id,
                               @AuthenticationPrincipal Long userId) {
        paperService.delete(id, userId);
        return Result.success();
    }

    @Operation(summary = "发布试卷")
    @PutMapping("/{id}/publish")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<Void> publish(@PathVariable("id") Long id,
                                @AuthenticationPrincipal Long userId) {
        paperService.publish(id, userId);
        return Result.success("发布成功", null);
    }

    @Operation(summary = "获取试卷质量报告")
    @GetMapping("/{id}/quality-report")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<PaperQualityReport> qualityReport(@PathVariable("id") Long id,
                                                    @AuthenticationPrincipal Long userId) {
        return Result.success(paperService.qualityReport(id, userId));
    }

    @Operation(summary = "一键换题")
    @PostMapping("/{id}/replace-question")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<ExamPaper> replaceQuestion(@PathVariable("id") Long id,
                                             @Valid @RequestBody ReplaceQuestionRequest req,
                                             @AuthenticationPrincipal Long userId) {
        return Result.success(paperService.replaceQuestion(id, req, userId));
    }

    @Operation(summary = "导出试卷")
    @GetMapping("/{id}/export")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public ResponseEntity<byte[]> export(@PathVariable("id") Long id,
                                         @RequestParam(name = "includeAnswer", defaultValue = "false") boolean includeAnswer,
                                         @AuthenticationPrincipal Long userId) {
        byte[] content = paperService.exportPaper(id, userId, includeAnswer);
        String filename = "paper-" + id + (includeAnswer ? "-with-answer" : "-question-only") + ".doc";
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, ContentDisposition.attachment()
                        .filename(filename, StandardCharsets.UTF_8)
                        .build().toString())
                .contentType(new MediaType("application", "msword"))
                .body(content);
    }
}
