package com.simon.examplus.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.simon.examplus.common.Result;
import com.simon.examplus.entity.*;
import com.simon.examplus.mapper.*;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.*;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.util.stream.Collectors;

@Tag(name = "统计分析")
@RestController
@RequestMapping("/stats")
@RequiredArgsConstructor
public class StatsController {

    private final SysUserMapper userMapper;
    private final QuestionMapper questionMapper;
    private final ExamPaperMapper paperMapper;
    private final ExamMapper examMapper;
    private final EduClassMapper eduClassMapper;
    private final KnowledgePointMapper knowledgePointMapper;
    private final ExamRecordMapper recordMapper;
    private final ExamAnswerDetailMapper answerDetailMapper;
    private final MistakeBookMapper mistakeBookMapper;

    @Operation(summary = "管理员/教师概览统计")
    @GetMapping("/overview")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<Map<String, Object>> overview(@AuthenticationPrincipal Long userId) {
        Map<String, Object> data = new HashMap<>();
        long userCount = userMapper.selectCount(new LambdaQueryWrapper<SysUser>().eq(SysUser::getDeleted, 0));
        long questionCount = questionMapper.selectCount(new LambdaQueryWrapper<Question>().eq(Question::getDeleted, 0));
        long paperCount = paperMapper.selectCount(new LambdaQueryWrapper<ExamPaper>().eq(ExamPaper::getDeleted, 0));
        long examCount = examMapper.selectCount(new LambdaQueryWrapper<Exam>().eq(Exam::getDeleted, 0));
        long recordCount = recordMapper.selectCount(new LambdaQueryWrapper<ExamRecord>().eq(ExamRecord::getDeleted, 0));
        // 使用 dashboard 期望的字段名
        data.put("userCount", userCount);
        data.put("questionCount", questionCount);
        data.put("paperCount", paperCount);
        data.put("examCount", examCount);
        data.put("recordCount", recordCount);
        return Result.success(data);
    }

    @Operation(summary = "管理员大屏/总览真实统计")
    @GetMapping("/admin/dashboard")
    @PreAuthorize("hasRole('ADMIN')")
    public Result<Map<String, Object>> adminDashboard() {
        Map<String, Object> data = new HashMap<>();

        long userCount = userMapper.selectCount(baseUserWrapper());
        long adminCount = userMapper.selectCount(baseUserWrapper().eq(SysUser::getRole, "ADMIN"));
        long teacherCount = userMapper.selectCount(baseUserWrapper().eq(SysUser::getRole, "TEACHER"));
        long studentCount = userMapper.selectCount(baseUserWrapper().eq(SysUser::getRole, "STUDENT"));
        long enabledUserCount = userMapper.selectCount(baseUserWrapper().eq(SysUser::getStatus, 1));

        long questionCount = questionMapper.selectCount(baseQuestionWrapper());
        long pendingQuestionCount = questionMapper.selectCount(baseQuestionWrapper().eq(Question::getReviewStatus, 0));
        long aiQuestionCount = questionMapper.selectCount(baseQuestionWrapper().eq(Question::getSource, 2));

        long paperCount = paperMapper.selectCount(basePaperWrapper());
        long publishedPaperCount = paperMapper.selectCount(basePaperWrapper().eq(ExamPaper::getStatus, 1));

        long examCount = examMapper.selectCount(baseExamWrapper());
        long upcomingExamCount = examMapper.selectCount(baseExamWrapper().eq(Exam::getStatus, 0));
        long ongoingExamCount = examMapper.selectCount(baseExamWrapper().eq(Exam::getStatus, 1));
        long finishedExamCount = examMapper.selectCount(baseExamWrapper().eq(Exam::getStatus, 2));

        long classCount = eduClassMapper.selectCount(baseClassWrapper());
        long knowledgePointCount = knowledgePointMapper.selectCount(baseKnowledgePointWrapper());
        long subjectCount = knowledgePointMapper.selectList(baseKnowledgePointWrapper()).stream()
                .map(KnowledgePoint::getSubject)
                .filter(x -> x != null && !x.isBlank())
                .distinct()
                .count();

        long recordCount = recordMapper.selectCount(baseRecordWrapper());
        long submittedRecordCount = recordMapper.selectCount(baseRecordWrapper().ge(ExamRecord::getStatus, 2));
        long gradedRecordCount = recordMapper.selectCount(baseRecordWrapper().ge(ExamRecord::getStatus, 3));
        long pendingGradeCount = recordMapper.selectCount(baseRecordWrapper().eq(ExamRecord::getStatus, 2));

        List<ExamRecord> scoredRecords = recordMapper.selectList(baseRecordWrapper()
                .ge(ExamRecord::getStatus, 2)
                .isNotNull(ExamRecord::getScore));
        double avgScore = scoredRecords.stream()
                .map(ExamRecord::getScore)
                .filter(Objects::nonNull)
                .mapToDouble(BigDecimal::doubleValue)
                .average()
                .orElse(0);
        long passCount = scoredRecords.stream()
                .filter(x -> x.getScore() != null && x.getScore().doubleValue() >= 60)
                .count();
        double passRate = scoredRecords.isEmpty() ? 0 : round1(passCount * 100.0 / scoredRecords.size());

        Map<String, Object> summary = new HashMap<>();
        summary.put("userCount", userCount);
        summary.put("adminCount", adminCount);
        summary.put("teacherCount", teacherCount);
        summary.put("studentCount", studentCount);
        summary.put("enabledUserCount", enabledUserCount);
        summary.put("questionCount", questionCount);
        summary.put("pendingQuestionCount", pendingQuestionCount);
        summary.put("aiQuestionCount", aiQuestionCount);
        summary.put("paperCount", paperCount);
        summary.put("publishedPaperCount", publishedPaperCount);
        summary.put("examCount", examCount);
        summary.put("upcomingExamCount", upcomingExamCount);
        summary.put("ongoingExamCount", ongoingExamCount);
        summary.put("finishedExamCount", finishedExamCount);
        summary.put("classCount", classCount);
        summary.put("knowledgePointCount", knowledgePointCount);
        summary.put("subjectCount", subjectCount);
        summary.put("recordCount", recordCount);
        summary.put("submittedRecordCount", submittedRecordCount);
        summary.put("gradedRecordCount", gradedRecordCount);
        summary.put("pendingGradeCount", pendingGradeCount);
        summary.put("avgScore", round1(avgScore));
        summary.put("passRate", passRate);
        summary.put("enabledUserRate", userCount == 0 ? 0 : round1(enabledUserCount * 100.0 / userCount));
        summary.put("paperPublishRate", paperCount == 0 ? 0 : round1(publishedPaperCount * 100.0 / paperCount));
        summary.put("questionReviewRate", questionCount == 0 ? 0 : round1((questionCount - pendingQuestionCount) * 100.0 / questionCount));
        summary.put("gradingRate", submittedRecordCount == 0 ? 0 : round1(gradedRecordCount * 100.0 / submittedRecordCount));

        List<String> monthLabels = new ArrayList<>();
        List<Long> monthlyActivity = new ArrayList<>();
        List<Long> monthlyMaintenance = new ArrayList<>();
        for (int i = 5; i >= 0; i--) {
            YearMonth month = YearMonth.now().minusMonths(i);
            LocalDateTime start = month.atDay(1).atStartOfDay();
            LocalDateTime end = month.atEndOfMonth().atTime(LocalTime.MAX);
            monthLabels.add(month.getMonthValue() + "月");

            long activity = userMapper.selectCount(baseUserWrapper().between(SysUser::getCreateTime, start, end))
                    + examMapper.selectCount(baseExamWrapper().between(Exam::getCreateTime, start, end))
                    + recordMapper.selectCount(baseRecordWrapper().between(ExamRecord::getCreateTime, start, end));
            long maintenance = questionMapper.selectCount(baseQuestionWrapper().between(Question::getCreateTime, start, end))
                    + paperMapper.selectCount(basePaperWrapper().between(ExamPaper::getCreateTime, start, end))
                    + knowledgePointMapper.selectCount(baseKnowledgePointWrapper().between(KnowledgePoint::getCreateTime, start, end))
                    + eduClassMapper.selectCount(baseClassWrapper().between(EduClass::getCreateTime, start, end));
            monthlyActivity.add(activity);
            monthlyMaintenance.add(maintenance);
        }

        List<String> weekLabels = new ArrayList<>();
        List<Long> weeklyVisits = new ArrayList<>();
        for (int i = 6; i >= 0; i--) {
            LocalDate day = LocalDate.now().minusDays(i);
            LocalDateTime start = day.atStartOfDay();
            LocalDateTime end = day.atTime(LocalTime.MAX);
            weekLabels.add(day.format(DateTimeFormatter.ofPattern("MM-dd")));
            long visits = recordMapper.selectCount(baseRecordWrapper().between(ExamRecord::getCreateTime, start, end))
                    + questionMapper.selectCount(baseQuestionWrapper().between(Question::getCreateTime, start, end))
                    + paperMapper.selectCount(basePaperWrapper().between(ExamPaper::getCreateTime, start, end));
            weeklyVisits.add(visits);
        }

        List<Map<String, Object>> moduleCounts = List.of(
                module("users", "用户管理", userCount),
                module("classes", "班级管理", classCount),
                module("knowledge-points", "知识点管理", knowledgePointCount),
                module("questions", "题库管理", questionCount),
                module("papers", "试卷管理", paperCount),
                module("exams", "考试管理", examCount)
        );

        List<Map<String, Object>> roleDistribution = List.of(
                module("ADMIN", "管理员", adminCount),
                module("TEACHER", "教师", teacherCount),
                module("STUDENT", "学生", studentCount)
        );

        List<Map<String, Object>> examStatusDistribution = List.of(
                module("upcoming", "未开始", upcomingExamCount),
                module("ongoing", "进行中", ongoingExamCount),
                module("finished", "已结束", finishedExamCount)
        );

        Map<String, Object> radar = new HashMap<>();
        radar.put("labels", List.of("账号启用率", "题目审核率", "试卷发布率", "考试完结率", "批改完成率"));
        radar.put("values", List.of(
                summary.get("enabledUserRate"),
                summary.get("questionReviewRate"),
                summary.get("paperPublishRate"),
                examCount == 0 ? 0 : round1(finishedExamCount * 100.0 / examCount),
                summary.get("gradingRate")
        ));

        List<Map<String, Object>> timeline = buildTimeline();
        List<Map<String, Object>> broadcasts = List.of(
                message("当前进行中考试", "系统内当前共有 " + ongoingExamCount + " 场考试处于进行中。"),
                message("待审核题目", "题库中仍有 " + pendingQuestionCount + " 道题等待审核。"),
                message("待批改答卷", "当前还有 " + pendingGradeCount + " 份答卷未完成批改。"),
                message("已发布试卷", "系统内已发布试卷 " + publishedPaperCount + " 套，可直接用于考试。")
        );

        data.put("summary", summary);
        data.put("monthlyTrend", Map.of(
                "labels", monthLabels,
                "activityData", monthlyActivity,
                "maintenanceData", monthlyMaintenance
        ));
        data.put("weeklyTrend", Map.of(
                "labels", weekLabels,
                "visitData", weeklyVisits
        ));
        data.put("moduleCounts", moduleCounts);
        data.put("roleDistribution", roleDistribution);
        data.put("examStatusDistribution", examStatusDistribution);
        data.put("radar", radar);
        data.put("timeline", timeline);
        data.put("broadcasts", broadcasts);
        return Result.success(data);
    }

    @Operation(summary = "考试成绩分布")
    @GetMapping("/exam/{examId}/score-dist")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<Map<String, Object>> examScoreDist(@PathVariable("examId") Long examId) {
        List<ExamRecord> records = recordMapper.selectByExamId(examId);
        List<ExamRecord> submitted = records.stream()
                .filter(r -> r.getStatus() >= 2 && r.getScore() != null)
                .collect(Collectors.toList());

        // 分数段统计 [0,60) [60,70) [70,80) [80,90) [90,100]
        int[] bins = new int[5];
        double total = 0;
        double max = 0, min = Double.MAX_VALUE;
        for (ExamRecord r : submitted) {
            double s = r.getScore().doubleValue();
            total += s;
            max = Math.max(max, s);
            min = Math.min(min, s);
            if (s < 60) bins[0]++;
            else if (s < 70) bins[1]++;
            else if (s < 80) bins[2]++;
            else if (s < 90) bins[3]++;
            else bins[4]++;
        }

        Map<String, Object> data = new HashMap<>();
        data.put("distribution", Map.of(
                "labels", List.of("0-59", "60-69", "70-79", "80-89", "90-100"),
                "data", List.of(bins[0], bins[1], bins[2], bins[3], bins[4])
        ));
        data.put("count", submitted.size());
        data.put("avg", submitted.isEmpty() ? 0 : Math.round(total / submitted.size() * 10.0) / 10.0);
        data.put("max", submitted.isEmpty() ? 0 : max);
        data.put("min", submitted.isEmpty() ? 0 : (min == Double.MAX_VALUE ? 0 : min));
        data.put("passRate", submitted.isEmpty() ? 0 :
                Math.round((double)(bins[1]+bins[2]+bins[3]+bins[4]) / submitted.size() * 100));
        return Result.success(data);
    }

    @Operation(summary = "学生个人统计")
    @GetMapping("/student/me")
    @PreAuthorize("hasRole('STUDENT')")
    public Result<Map<String, Object>> myStats(@AuthenticationPrincipal Long userId) {
        List<ExamRecord> records = recordMapper.selectByStudentId(userId);
        List<ExamRecord> submitted = records.stream()
                .filter(r -> r.getStatus() >= 2 && r.getScore() != null)
                .collect(Collectors.toList());

        double avgScore = submitted.isEmpty() ? 0 :
                submitted.stream().mapToDouble(r -> r.getScore().doubleValue()).average().orElse(0);
        long passCount = submitted.stream().filter(r -> r.getScore().doubleValue() >= 60).count();
        double passRate = submitted.isEmpty() ? 0.0 : (double) passCount / submitted.size();
        long mistakeCount = mistakeBookMapper.selectCount(
                new LambdaQueryWrapper<MistakeBook>().eq(MistakeBook::getStudentId, userId).eq(MistakeBook::getDeleted, 0)
        );

        Map<String, Object> data = new HashMap<>();
        data.put("totalExams", submitted.size());
        data.put("avgScore", Math.round(avgScore * 10.0) / 10.0);
        data.put("passRate", Math.round(passRate * 1000.0) / 1000.0);
        data.put("mistakeCount", mistakeCount);
        return Result.success(data);
    }

    private LambdaQueryWrapper<SysUser> baseUserWrapper() {
        return new LambdaQueryWrapper<SysUser>().eq(SysUser::getDeleted, 0);
    }

    private LambdaQueryWrapper<Question> baseQuestionWrapper() {
        return new LambdaQueryWrapper<Question>().eq(Question::getDeleted, 0);
    }

    private LambdaQueryWrapper<ExamPaper> basePaperWrapper() {
        return new LambdaQueryWrapper<ExamPaper>().eq(ExamPaper::getDeleted, 0);
    }

    private LambdaQueryWrapper<Exam> baseExamWrapper() {
        return new LambdaQueryWrapper<Exam>().eq(Exam::getDeleted, 0);
    }

    private LambdaQueryWrapper<EduClass> baseClassWrapper() {
        return new LambdaQueryWrapper<EduClass>().eq(EduClass::getDeleted, 0);
    }

    private LambdaQueryWrapper<KnowledgePoint> baseKnowledgePointWrapper() {
        return new LambdaQueryWrapper<KnowledgePoint>().eq(KnowledgePoint::getDeleted, 0);
    }

    private LambdaQueryWrapper<ExamRecord> baseRecordWrapper() {
        return new LambdaQueryWrapper<ExamRecord>().eq(ExamRecord::getDeleted, 0);
    }

    private double round1(double value) {
        return Math.round(value * 10.0) / 10.0;
    }

    private Map<String, Object> module(String key, String label, long value) {
        Map<String, Object> item = new HashMap<>();
        item.put("key", key);
        item.put("label", label);
        item.put("value", value);
        return item;
    }

    private Map<String, Object> message(String title, String desc) {
        Map<String, Object> item = new HashMap<>();
        item.put("title", title);
        item.put("desc", desc);
        return item;
    }

    private List<Map<String, Object>> buildTimeline() {
        List<Map<String, Object>> events = new ArrayList<>();

        examMapper.selectList(baseExamWrapper()
                        .orderByDesc(Exam::getCreateTime)
                        .last("LIMIT 3"))
                .forEach(exam -> events.add(event(
                        "创建考试《" + exam.getTitle() + "》",
                        "考试管理 / " + safeTime(exam.getCreateTime()),
                        exam.getCreateTime()
                )));

        paperMapper.selectList(basePaperWrapper()
                        .orderByDesc(ExamPaper::getCreateTime)
                        .last("LIMIT 3"))
                .forEach(paper -> events.add(event(
                        "新增试卷《" + paper.getTitle() + "》",
                        "试卷管理 / " + nullSafe(paper.getSubject()),
                        paper.getCreateTime()
                )));

        questionMapper.selectList(baseQuestionWrapper()
                        .orderByDesc(Question::getCreateTime)
                        .last("LIMIT 3"))
                .forEach(question -> events.add(event(
                        "录入题目：" + brief(question.getTitle()),
                        "题库管理 / " + nullSafe(question.getSubject()),
                        question.getCreateTime()
                )));

        eduClassMapper.selectList(baseClassWrapper()
                        .orderByDesc(EduClass::getCreateTime)
                        .last("LIMIT 3"))
                .forEach(clazz -> events.add(event(
                        "创建班级《" + clazz.getClassName() + "》",
                        "班级管理 / 学生数 " + (clazz.getStudentCount() == null ? 0 : clazz.getStudentCount()),
                        clazz.getCreateTime()
                )));

        return events.stream()
                .sorted((a, b) -> {
                    LocalDateTime ta = (LocalDateTime) a.get("_time");
                    LocalDateTime tb = (LocalDateTime) b.get("_time");
                    if (ta == null && tb == null) return 0;
                    if (ta == null) return 1;
                    if (tb == null) return -1;
                    return tb.compareTo(ta);
                })
                .limit(6)
                .peek(x -> {
                    LocalDateTime time = (LocalDateTime) x.remove("_time");
                    x.put("time", safeTime(time));
                })
                .collect(Collectors.toList());
    }

    private Map<String, Object> event(String title, String meta, LocalDateTime time) {
        Map<String, Object> item = new HashMap<>();
        item.put("title", title);
        item.put("meta", meta);
        item.put("_time", time);
        return item;
    }

    private String safeTime(LocalDateTime time) {
        if (time == null) {
            return "-";
        }
        return time.format(DateTimeFormatter.ofPattern("MM-dd HH:mm"));
    }

    private String nullSafe(String text) {
        return text == null || text.isBlank() ? "未分类" : text;
    }

    private String brief(String text) {
        if (text == null || text.isBlank()) {
            return "未命名题目";
        }
        return text.length() > 20 ? text.substring(0, 20) + "..." : text;
    }
}
