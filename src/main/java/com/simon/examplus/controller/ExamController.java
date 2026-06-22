package com.simon.examplus.controller;

import com.simon.examplus.common.Result;
import com.simon.examplus.dto.exam.ExamCreateRequest;
import com.simon.examplus.dto.exam.ManualGradeRequest;
import com.simon.examplus.dto.exam.SaveAnswerRequest;
import com.simon.examplus.entity.ExamAnswerDetail;
import com.simon.examplus.entity.Exam;
import com.simon.examplus.entity.ExamRecord;
import com.simon.examplus.service.ExamService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@Tag(name = "考试管理")
@RestController
@RequestMapping("/exam")
@RequiredArgsConstructor
public class ExamController {

    private final ExamService examService;

    // ========== 教师端 ==========

    @Operation(summary = "教师端：查询我的考试列表")
    @GetMapping("/teacher/list")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<List<Exam>> listByTeacher(@AuthenticationPrincipal Long userId) {
        return Result.success(examService.listByTeacher(userId));
    }

    @Operation(summary = "考试详情")
    @GetMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<Exam> detail(@PathVariable("id") Long id,
                               @AuthenticationPrincipal Long userId) {
        return Result.success(examService.getDetail(id, userId));
    }

    @Operation(summary = "创建考试")
    @PostMapping
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<Exam> create(@Valid @RequestBody ExamCreateRequest req,
                               @AuthenticationPrincipal Long userId) {
        return Result.success(examService.create(req, userId));
    }

    @Operation(summary = "修改考试")
    @PutMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<Void> update(@PathVariable("id") Long id,
                               @Valid @RequestBody ExamCreateRequest req,
                               @AuthenticationPrincipal Long userId) {
        examService.update(id, req, userId);
        return Result.success();
    }

    @Operation(summary = "删除考试")
    @DeleteMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<Void> delete(@PathVariable("id") Long id, @AuthenticationPrincipal Long userId) {
        examService.delete(id, userId);
        return Result.success();
    }

    @Operation(summary = "手动更新考试状态（开始/结束）")
    @PutMapping("/{id}/status/{status}")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<Void> updateStatus(@PathVariable("id") Long id, @PathVariable("status") Integer status,
                                     @AuthenticationPrincipal Long userId) {
        examService.updateStatus(id, status, userId);
        return Result.success();
    }

    @Operation(summary = "考试监控数据")
    @GetMapping("/{id}/monitor")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<Map<String, Object>> monitor(@PathVariable("id") Long id,
                                               @AuthenticationPrincipal Long userId) {
        return Result.success(examService.getMonitor(id, userId));
    }

    @Operation(summary = "查看考试成绩单")
    @GetMapping("/{id}/records")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<List<ExamRecord>> records(@PathVariable("id") Long id,
                                            @AuthenticationPrincipal Long userId) {
        return Result.success(examService.listRecords(id, userId));
    }

    // ========== 学生端 ==========

    @Operation(summary = "学生端：查询可参加的考试")
    @GetMapping("/student/available")
    @PreAuthorize("hasRole('STUDENT')")
    public Result<List<Exam>> listAvailable(@AuthenticationPrincipal Long userId) {
        return Result.success(examService.listAvailable(userId));
    }

    @Operation(summary = "学生进入考试")
    @PostMapping("/{examId}/start")
    @PreAuthorize("hasRole('STUDENT')")
    public Result<ExamRecord> startExam(@PathVariable("examId") Long examId,
                                        @AuthenticationPrincipal Long userId,
                                        HttpServletRequest request) {
        String ip = getClientIp(request);
        return Result.success(examService.startExam(examId, userId, ip));
    }

    @Operation(summary = "自动保存答案")
    @PostMapping("/answer/save")
    @PreAuthorize("hasRole('STUDENT')")
    public Result<Void> saveAnswers(@RequestBody SaveAnswerRequest req,
                                    @AuthenticationPrincipal Long userId) {
        examService.saveAnswers(req, userId);
        return Result.success();
    }

    @Operation(summary = "提交答卷")
    @PostMapping("/record/{recordId}/submit")
    @PreAuthorize("hasRole('STUDENT')")
    public Result<ExamRecord> submit(@PathVariable("recordId") Long recordId,
                                     @RequestBody(required = false) SaveAnswerRequest req,
                                     @AuthenticationPrincipal Long userId) {
        return Result.success(examService.submitExam(recordId, req, userId));
    }

    @Operation(summary = "查看答卷详情")
    @GetMapping("/record/{recordId}")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER','STUDENT')")
    public Result<ExamRecord> recordDetail(@PathVariable("recordId") Long recordId,
                                           @AuthenticationPrincipal Long userId) {
        return Result.success(examService.getRecordDetail(recordId, userId));
    }

    @Operation(summary = "教师/管理员人工批改单题")
    @PutMapping("/record/{recordId}/detail/{detailId}/grade")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<ExamAnswerDetail> manualGrade(@PathVariable("recordId") Long recordId,
                                                @PathVariable("detailId") Long detailId,
                                                @Valid @RequestBody ManualGradeRequest request,
                                                @AuthenticationPrincipal Long userId) {
        return Result.success(examService.manualGradeDetail(recordId, detailId, request, userId));
    }

    @Operation(summary = "学生：查询我的所有答卷记录")
    @GetMapping("/student/records")
    @PreAuthorize("hasRole('STUDENT')")
    public Result<List<ExamRecord>> myRecords(@AuthenticationPrincipal Long userId) {
        return Result.success(examService.listMyRecords(userId));
    }

    @Operation(summary = "上报切屏")
    @PostMapping("/record/{recordId}/cheat")
    @PreAuthorize("hasRole('STUDENT')")
    public Result<Void> reportCheat(@PathVariable("recordId") Long recordId,
                                    @AuthenticationPrincipal Long userId) {
        examService.reportCheat(recordId, userId);
        return Result.success();
    }

    private String getClientIp(HttpServletRequest request) {
        String ip = request.getHeader("X-Forwarded-For");
        if (ip == null || ip.isEmpty()) ip = request.getRemoteAddr();
        return ip;
    }
}
