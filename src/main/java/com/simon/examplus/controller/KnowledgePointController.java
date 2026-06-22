package com.simon.examplus.controller;

import com.simon.examplus.common.Result;
import com.simon.examplus.dto.knowledge.KnowledgePointCreateRequest;
import com.simon.examplus.entity.KnowledgePoint;
import com.simon.examplus.service.KnowledgePointService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@Tag(name = "知识点字典")
@RestController
@RequestMapping("/knowledge-point")
@RequiredArgsConstructor
public class KnowledgePointController {

    private final KnowledgePointService knowledgePointService;

    @Operation(summary = "查询学科列表")
    @GetMapping("/subjects")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<List<String>> subjects() {
        return Result.success(knowledgePointService.listSubjects());
    }

    @Operation(summary = "查询知识点列表")
    @GetMapping("/list")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<List<KnowledgePoint>> list(@RequestParam(value = "subject", required = false) String subject,
                                             @AuthenticationPrincipal Long userId) {
        return Result.success(knowledgePointService.list(subject, userId));
    }

    @Operation(summary = "新增知识点")
    @PostMapping
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<KnowledgePoint> create(@Valid @RequestBody KnowledgePointCreateRequest req,
                                         @AuthenticationPrincipal Long userId) {
        return Result.success(knowledgePointService.create(req, userId));
    }

    @Operation(summary = "更新知识点")
    @PutMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<KnowledgePoint> update(@PathVariable("id") Long id,
                                         @Valid @RequestBody KnowledgePointCreateRequest req,
                                         @AuthenticationPrincipal Long userId) {
        return Result.success(knowledgePointService.update(id, req, userId));
    }

    @Operation(summary = "删除知识点")
    @DeleteMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<Void> delete(@PathVariable("id") Long id,
                               @AuthenticationPrincipal Long userId) {
        knowledgePointService.delete(id, userId);
        return Result.success();
    }
}
