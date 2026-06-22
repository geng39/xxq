package com.simon.examplus.controller;

import com.simon.examplus.common.Result;
import com.simon.examplus.dto.ai.ChatRequest;
import com.simon.examplus.dto.ai.CreateSessionRequest;
import com.simon.examplus.entity.*;
import com.simon.examplus.mapper.ExamAnswerDetailMapper;
import com.simon.examplus.mapper.ExamRecordMapper;
import com.simon.examplus.service.AiQaService;
import com.simon.examplus.service.AiService;
import com.simon.examplus.service.ExamService;
import com.simon.examplus.service.MistakeBookService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.util.List;

@Tag(name = "AI功能")
@RestController
@RequestMapping("/ai")
@RequiredArgsConstructor
public class AiController {

    private final AiService aiService;
    private final AiQaService aiQaService;
    private final MistakeBookService mistakeBookService;
    private final ExamService examService;
    private final ExamAnswerDetailMapper answerDetailMapper;
    private final ExamRecordMapper recordMapper;

    // ===== AI批改 =====

    @Operation(summary = "AI批改一份答卷的主观题")
    @PostMapping("/grade/{recordId}")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<Void> gradeRecord(@PathVariable("recordId") Long recordId,
                                    @AuthenticationPrincipal Long userId) {
        examService.getRecordDetail(recordId, userId);
        List<ExamAnswerDetail> details = answerDetailMapper.selectWithQuestionByRecordId(recordId);
        for (ExamAnswerDetail detail : details) {
            Question q = detail.getQuestion();
            if (q == null || q.getType() != 5) continue;  // 只批改简答题
            if (detail.getGradingStatus() >= 1) continue;  // 已批改跳过

            if (isBlankAnswer(detail.getStudentAnswer())) {
                detail.setScore(BigDecimal.ZERO);
                detail.setAiComment("未作答，得 0 分");
                detail.setGradingStatus(1);
                detail.setIsCorrect(0);
                answerDetailMapper.updateById(detail);
                continue;
            }

            // 获取题目满分
            double maxScore = q.getScore() != null ? q.getScore().doubleValue() : 10.0;
            AiService.AiGradeResult result = aiService.gradeSubjectiveAnswer(
                    q.getTitle(),
                    q.getAnswer() != null ? q.getAnswer() : "",
                    detail.getStudentAnswer() != null ? detail.getStudentAnswer() : "",
                    maxScore
            );
            detail.setScore(BigDecimal.valueOf(result.score()));
            detail.setAiComment(result.comment());
            detail.setGradingStatus(1);
            detail.setIsCorrect(result.score() >= maxScore * 0.6 ? 1 : 0);
            answerDetailMapper.updateById(detail);
        }

        // 更新答卷主观题总分
        updateRecordSubjectiveScore(recordId);
        return Result.success();
    }

    @Operation(summary = "AI批改单道主观题")
    @PostMapping("/grade/detail/{detailId}")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<ExamAnswerDetail> gradeDetail(@PathVariable("detailId") Long detailId,
                                                @AuthenticationPrincipal Long userId) {
        ExamAnswerDetail detail = answerDetailMapper.selectById(detailId);
        if (detail == null) return Result.success(null);
        examService.getRecordDetail(detail.getRecordId(), userId);

        List<ExamAnswerDetail> withQ = answerDetailMapper.selectWithQuestionByRecordId(detail.getRecordId());
        ExamAnswerDetail detailWithQ = withQ.stream()
                .filter(d -> d.getId().equals(detailId)).findFirst().orElse(detail);

        Question q = detailWithQ.getQuestion();
        if (q != null && q.getType() == 5) {
            if (isBlankAnswer(detailWithQ.getStudentAnswer())) {
                detailWithQ.setScore(BigDecimal.ZERO);
                detailWithQ.setAiComment("未作答，得 0 分");
                detailWithQ.setGradingStatus(1);
                detailWithQ.setIsCorrect(0);
                answerDetailMapper.updateById(detailWithQ);
                updateRecordSubjectiveScore(detailWithQ.getRecordId());
                return Result.success(detailWithQ);
            }
            double maxScore = q.getScore() != null ? q.getScore().doubleValue() : 10.0;
            AiService.AiGradeResult result = aiService.gradeSubjectiveAnswer(
                    q.getTitle(), q.getAnswer() != null ? q.getAnswer() : "",
                    detailWithQ.getStudentAnswer() != null ? detailWithQ.getStudentAnswer() : "",
                    maxScore
            );
            detailWithQ.setScore(BigDecimal.valueOf(result.score()));
            detailWithQ.setAiComment(result.comment());
            detailWithQ.setGradingStatus(1);
            answerDetailMapper.updateById(detailWithQ);
            updateRecordSubjectiveScore(detailWithQ.getRecordId());
        }
        return Result.success(detailWithQ);
    }

    // ===== AI答疑 =====

    @Operation(summary = "创建答疑会话")
    @PostMapping("/qa/session")
    @PreAuthorize("hasRole('STUDENT')")
    public Result<AiQaSession> createSession(@RequestBody CreateSessionRequest req,
                                             @AuthenticationPrincipal Long userId) {
        return Result.success(aiQaService.createSession(req, userId));
    }

    @Operation(summary = "发送消息")
    @PostMapping("/qa/chat")
    @PreAuthorize("hasRole('STUDENT')")
    public Result<AiQaMessage> chat(@Valid @RequestBody ChatRequest req,
                                    @AuthenticationPrincipal Long userId) {
        return Result.success(aiQaService.chat(req, userId));
    }

    @Operation(summary = "获取会话列表")
    @GetMapping("/qa/sessions")
    @PreAuthorize("hasRole('STUDENT')")
    public Result<List<AiQaSession>> listSessions(@AuthenticationPrincipal Long userId) {
        return Result.success(aiQaService.listSessions(userId));
    }

    @Operation(summary = "获取会话消息")
    @GetMapping("/qa/session/{id}")
    @PreAuthorize("hasRole('STUDENT')")
    public Result<AiQaSession> getSession(@PathVariable("id") Long id,
                                          @AuthenticationPrincipal Long userId) {
        return Result.success(aiQaService.getSessionWithMessages(id, userId));
    }

    // ===== 错题本 =====

    @Operation(summary = "获取错题本")
    @GetMapping("/mistake/list")
    @PreAuthorize("hasRole('STUDENT')")
    public Result<List<MistakeBook>> listMistakes(
            @AuthenticationPrincipal Long userId) {
        return Result.success(mistakeBookService.listByStudent(userId));
    }

    @Operation(summary = "从答卷收录错题")
    @PostMapping("/mistake/collect/{recordId}")
    @PreAuthorize("hasRole('STUDENT')")
    public Result<Void> collectMistakes(@PathVariable("recordId") Long recordId,
                                        @AuthenticationPrincipal Long userId) {
        mistakeBookService.collectFromRecord(recordId, userId);
        return Result.success();
    }

    @Operation(summary = "更新错题掌握状态")
    @PutMapping("/mistake/{id}/mastery/{status}")
    @PreAuthorize("hasRole('STUDENT')")
    public Result<Void> updateMastery(@PathVariable("id") Long id, @PathVariable("status") Integer status,
                                      @AuthenticationPrincipal Long userId) {
        mistakeBookService.updateMastery(id, status, userId);
        return Result.success();
    }

    @Operation(summary = "删除错题")
    @DeleteMapping("/mistake/{id}")
    @PreAuthorize("hasRole('STUDENT')")
    public Result<Void> deleteMistake(@PathVariable("id") Long id,
                                      @AuthenticationPrincipal Long userId) {
        mistakeBookService.delete(id, userId);
        return Result.success();
    }

    // ===== 统计 =====

    @Operation(summary = "获取系统概览统计")
    @GetMapping("/stats/overview")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<java.util.Map<String, Object>> overview(@AuthenticationPrincipal Long userId) {
        java.util.Map<String, Object> data = new java.util.HashMap<>();
        // 基础统计可以在这里添加
        return Result.success(data);
    }

    // ===== 私有方法 =====
    private void updateRecordSubjectiveScore(Long recordId) {
        List<ExamAnswerDetail> all = answerDetailMapper.selectWithQuestionByRecordId(recordId);
        BigDecimal subjectiveScore = BigDecimal.ZERO;
        boolean allGraded = true;
        for (ExamAnswerDetail d : all) {
            if (d.getQuestion() != null && d.getQuestion().getType() == 5) {
                if (d.getGradingStatus() == 0) { allGraded = false; continue; }
                subjectiveScore = subjectiveScore.add(d.getScore() != null ? d.getScore() : BigDecimal.ZERO);
            }
        }
        ExamRecord record = recordMapper.selectById(recordId);
        if (record != null) {
            record.setSubjectiveScore(subjectiveScore);
            BigDecimal objScore = record.getObjectiveScore() != null ? record.getObjectiveScore() : BigDecimal.ZERO;
            record.setScore(objScore.add(subjectiveScore));
            if (allGraded) record.setStatus(3);
            recordMapper.updateById(record);
            mistakeBookService.collectFromRecord(recordId, record.getStudentId());
        }
    }

    private boolean isBlankAnswer(String answer) {
        if (!StringUtils.hasText(answer)) {
            return true;
        }
        String normalized = answer
                .replace("&nbsp;", " ")
                .replace("<br>", " ")
                .replace("<br/>", " ")
                .replace("<br />", " ")
                .replaceAll("<[^>]+>", " ")
                .replaceAll("\\s+", "");
        return normalized.isEmpty();
    }
}
