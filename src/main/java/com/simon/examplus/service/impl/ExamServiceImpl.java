package com.simon.examplus.service.impl;

import com.baomidou.mybatisplus.core.conditions.update.LambdaUpdateWrapper;
import com.simon.examplus.common.ResultCode;
import com.simon.examplus.dto.exam.ExamCreateRequest;
import com.simon.examplus.dto.exam.ManualGradeRequest;
import com.simon.examplus.dto.exam.SaveAnswerRequest;
import com.simon.examplus.entity.*;
import com.simon.examplus.exception.BusinessException;
import com.simon.examplus.mapper.*;
import com.simon.examplus.service.ExamService;
import com.simon.examplus.service.MistakeBookService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
public class ExamServiceImpl implements ExamService {

    private final ExamMapper examMapper;
    private final ExamRecordMapper recordMapper;
    private final ExamAnswerDetailMapper answerDetailMapper;
    private final PaperQuestionMapper paperQuestionMapper;
    private final ExamPaperMapper paperMapper;
    private final ExamStudentMapper examStudentMapper;
    private final MistakeBookService mistakeBookService;
    private final SysUserMapper userMapper;

    // ===========================
    // 教师端
    // ===========================

    @Override
    public List<Exam> listByTeacher(Long teacherId) {
        if (isAdmin(teacherId)) {
            return examMapper.selectAllForAdmin();
        }
        return examMapper.selectByTeacherId(teacherId);
    }

    @Override
    public Exam getDetail(Long id, Long teacherId) {
        Exam exam = examMapper.selectById(id);
        if (exam == null) {
            throw new BusinessException(ResultCode.EXAM_NOT_FOUND);
        }
        ensureTeacherCanAccess(exam.getTeacherId(), teacherId);
        if ("import".equalsIgnoreCase(exam.getScopeType())) {
            exam.setStudentIds(examStudentMapper.selectByExamId(id).stream()
                    .map(ExamStudent::getStudentId)
                    .filter(x -> x != null)
                    .distinct()
                    .collect(Collectors.toList()));
        }
        return exam;
    }

    @Override
    @Transactional
    public Exam create(ExamCreateRequest req, Long teacherId) {
        ExamPaper paper = paperMapper.selectById(req.getPaperId());
        if (paper == null) throw new BusinessException(ResultCode.PAPER_NOT_FOUND);

        Exam exam = new Exam();
        exam.setTitle(req.getTitle());
        exam.setPaperId(req.getPaperId());
        exam.setClassId(req.getClassId());
        exam.setTeacherId(teacherId);
        exam.setStartTime(req.getStartTime());
        exam.setEndTime(req.getEndTime());
        exam.setDuration(req.getDuration() != null ? req.getDuration() : paper.getDuration());
        exam.setAntiCheat(req.getAntiCheat());
        exam.setShuffleQuestion(req.getShuffleQuestion());
        exam.setShuffleOption(req.getShuffleOption());
        exam.setDescription(req.getDescription());
        exam.setScopeType(StringUtils.hasText(req.getScopeType()) ? req.getScopeType() : "class");
        exam.setStatus(0);
        examMapper.insert(exam);

        bindExamStudents(exam.getId(), req);

        // 自动根据时间判断状态
        updateExamStatus(exam);
        return exam;
    }

    @Override
    public void update(Long id, ExamCreateRequest req, Long teacherId) {
        Exam exam = examMapper.selectById(id);
        if (exam == null) throw new BusinessException(ResultCode.EXAM_NOT_FOUND);
        ensureTeacherCanAccess(exam.getTeacherId(), teacherId);
        if (exam.getStatus() != null && exam.getStatus() != 0) {
            throw new BusinessException(ResultCode.PARAM_ERROR.getCode(), "只有未开始的考试可以编辑");
        }
        exam.setTitle(req.getTitle());
        exam.setPaperId(req.getPaperId());
        exam.setStartTime(req.getStartTime());
        exam.setEndTime(req.getEndTime());
        exam.setDuration(req.getDuration());
        exam.setDescription(req.getDescription());
        exam.setAntiCheat(req.getAntiCheat());
        exam.setShuffleQuestion(req.getShuffleQuestion());
        exam.setShuffleOption(req.getShuffleOption());
        exam.setScopeType(StringUtils.hasText(req.getScopeType()) ? req.getScopeType() : "class");
        exam.setClassId(req.getClassId());
        examMapper.updateById(exam);
        examStudentMapper.deleteByExamId(id);
        bindExamStudents(id, req);
        updateExamStatus(exam);
    }

    @Override
    public void delete(Long id, Long teacherId) {
        Exam exam = examMapper.selectById(id);
        if (exam == null) throw new BusinessException(ResultCode.EXAM_NOT_FOUND);
        ensureTeacherCanAccess(exam.getTeacherId(), teacherId);
        examMapper.deleteById(id);
    }

    @Override
    public void updateStatus(Long id, Integer status, Long teacherId) {
        Exam exam = examMapper.selectById(id);
        if (exam == null) throw new BusinessException(ResultCode.EXAM_NOT_FOUND);
        ensureTeacherCanAccess(exam.getTeacherId(), teacherId);
        examMapper.updateStatus(id, status);
    }

    @Override
    public Map<String, Object> getMonitor(Long examId, Long teacherId) {
        Exam exam = examMapper.selectById(examId);
        if (exam == null) throw new BusinessException(ResultCode.EXAM_NOT_FOUND);
        ensureTeacherCanAccess(exam.getTeacherId(), teacherId);
        List<ExamRecord> records = recordMapper.selectByExamId(examId);
        long total = records.size();
        long started = records.stream().filter(r -> r.getStatus() >= 1).count();
        long submitted = records.stream().filter(r -> r.getStatus() >= 2).count();
        Map<String, Object> map = new HashMap<>();
        map.put("total", total);
        map.put("started", started);
        map.put("submitted", submitted);
        map.put("online", started - submitted);
        return map;
    }

    @Override
    public List<ExamRecord> listRecords(Long examId, Long teacherId) {
        Exam exam = examMapper.selectById(examId);
        if (exam == null) throw new BusinessException(ResultCode.EXAM_NOT_FOUND);
        ensureTeacherCanAccess(exam.getTeacherId(), teacherId);
        return recordMapper.selectByExamId(examId);
    }

    // ===========================
    // 学生端
    // ===========================

    @Override
    public List<Exam> listAvailable(Long studentId) {
        // 自动更新考试状态
        List<Exam> exams = examMapper.selectAvailableForStudent(studentId);
        exams.forEach(this::updateExamStatus);
        return exams;
    }

    @Override
    @Transactional
    public ExamRecord startExam(Long examId, Long studentId, String ip) {
        Exam exam = examMapper.selectById(examId);
        if (exam == null) throw new BusinessException(ResultCode.EXAM_NOT_FOUND);

        // 更新状态
        updateExamStatus(exam);
        if (exam.getStatus() == 0) throw new BusinessException(ResultCode.EXAM_NOT_STARTED);
        if (exam.getStatus() == 2) throw new BusinessException(ResultCode.EXAM_ENDED);

        // 名单校验
        long allowed = examStudentMapper.countByExamAndStudent(examId, studentId);
        if (allowed <= 0) {
            throw new BusinessException(ResultCode.FORBIDDEN.getCode(), "你不在本场考试名单中");
        }

        // 检查是否已有记录
        ExamRecord existing = recordMapper.selectByExamAndStudent(examId, studentId);
        if (existing != null) {
            if (existing.getStatus() >= 2) throw new BusinessException(ResultCode.EXAM_ALREADY_SUBMITTED);
            return getRecordDetail(existing.getId(), studentId);
        }

        // 创建答卷记录
        ExamRecord record = new ExamRecord();
        record.setExamId(examId);
        record.setStudentId(studentId);
        record.setPaperId(exam.getPaperId());
        record.setStartTime(LocalDateTime.now());
        record.setStatus(1);
        record.setCheatCount(0);
        record.setIpAddress(ip);
        recordMapper.insert(record);

        // 初始化每道题的答案记录（空答案）
        List<PaperQuestion> pqs = paperQuestionMapper.selectWithQuestionByPaperId(exam.getPaperId());
        for (PaperQuestion pq : pqs) {
            ExamAnswerDetail detail = new ExamAnswerDetail();
            detail.setRecordId(record.getId());
            detail.setQuestionId(pq.getQuestionId());
            detail.setStudentAnswer("");
            detail.setGradingStatus(0);
            answerDetailMapper.insert(detail);
        }

        return getRecordDetail(record.getId(), studentId);
    }

    @Override
    @Transactional
    public void saveAnswers(SaveAnswerRequest req, Long studentId) {
        if (req.getAnswers() == null || req.getAnswers().isEmpty()) return;
        req.getAnswers().forEach((questionId, answer) -> {
            ExamAnswerDetail detail = answerDetailMapper.selectByRecordAndQuestion(req.getRecordId(), questionId);
            if (detail != null) {
                detail.setStudentAnswer(answer);
                answerDetailMapper.updateById(detail);
            }
        });
    }

    @Override
    @Transactional
    public ExamRecord submitExam(Long recordId, SaveAnswerRequest req, Long studentId) {
        ExamRecord record = recordMapper.selectById(recordId);
        if (record == null) throw new BusinessException(ResultCode.EXAM_RECORD_NOT_FOUND);
        if (!record.getStudentId().equals(studentId)) throw new BusinessException(ResultCode.FORBIDDEN);
        if (record.getStatus() >= 2) throw new BusinessException(ResultCode.EXAM_ALREADY_SUBMITTED);

        // 最后一次保存答案
        if (req != null && req.getAnswers() != null) {
            saveAnswers(req, studentId);
        }

        // 获取所有答案和题目，进行客观题自动批改
        List<ExamAnswerDetail> details = answerDetailMapper.selectWithQuestionByRecordId(recordId);
        BigDecimal objectiveScore = BigDecimal.ZERO;
        BigDecimal subjectiveScore = BigDecimal.ZERO;
        boolean hasSubjective = false;

        for (ExamAnswerDetail detail : details) {
            Question q = detail.getQuestion();
            if (q == null) continue;
            int type = q.getType();
            String studentAns = detail.getStudentAnswer() == null ? "" : detail.getStudentAnswer().trim();
            String correctAns = q.getAnswer() == null ? "" : q.getAnswer().trim();

            // 获取该题分值
            BigDecimal qScore = getQuestionScore(recordId, detail.getQuestionId(), record.getPaperId());

            if (type == 1 || type == 3) {
                // 单选/判断：完全匹配
                boolean correct = studentAns.equalsIgnoreCase(correctAns);
                detail.setIsCorrect(correct ? 1 : 0);
                detail.setScore(correct ? qScore : BigDecimal.ZERO);
                detail.setGradingStatus(1);
                objectiveScore = objectiveScore.add(detail.getScore());

            } else if (type == 2) {
                // 多选题：部分得分（得分比例=选对/全对）
                String[] studentOpts = studentAns.isEmpty() ? new String[0] : studentAns.split(",");
                String[] correctOpts = correctAns.isEmpty() ? new String[0] : correctAns.split(",");
                java.util.Set<String> sSet = new java.util.HashSet<>(java.util.Arrays.asList(studentOpts));
                java.util.Set<String> cSet = new java.util.HashSet<>(java.util.Arrays.asList(correctOpts));
                if (sSet.equals(cSet)) {
                    detail.setIsCorrect(1);
                    detail.setScore(qScore);
                } else if (!java.util.Collections.disjoint(sSet, cSet) && sSet.size() <= cSet.size()) {
                    // 部分正确
                    long correct2 = sSet.stream().filter(cSet::contains).count();
                    BigDecimal partial = qScore.multiply(BigDecimal.valueOf(correct2))
                            .divide(BigDecimal.valueOf(cSet.size()), 1, java.math.RoundingMode.HALF_UP);
                    detail.setIsCorrect(2);
                    detail.setScore(partial);
                } else {
                    detail.setIsCorrect(0);
                    detail.setScore(BigDecimal.ZERO);
                }
                detail.setGradingStatus(1);
                objectiveScore = objectiveScore.add(detail.getScore());

            } else if (type == 4) {
                // 填空题：支持多空按空匹配和部分得分
                FillBlankResult fillBlankResult = gradeFillBlankQuestion(studentAns, correctAns, qScore);
                detail.setIsCorrect(fillBlankResult.isCorrect());
                detail.setScore(fillBlankResult.score());
                detail.setGradingStatus(1);
                objectiveScore = objectiveScore.add(detail.getScore());

            } else {
                // 主观题(简答)：待AI或教师批改
                hasSubjective = true;
                detail.setIsCorrect(null);
                detail.setScore(BigDecimal.ZERO);
                detail.setGradingStatus(0);
            }

            answerDetailMapper.updateById(detail);
        }

        // 更新答卷记录
        record.setStatus(hasSubjective ? 2 : 3);
        record.setSubmitTime(LocalDateTime.now());
        record.setObjectiveScore(objectiveScore);
        record.setSubjectiveScore(subjectiveScore);
        record.setScore(objectiveScore.add(subjectiveScore));
        recordMapper.updateById(record);
        mistakeBookService.collectFromRecord(recordId, studentId);

        return getRecordDetail(recordId, studentId);
    }

    @Override
    public ExamRecord getRecordDetail(Long recordId, Long userId) {
        ExamRecord record = recordMapper.selectById(recordId);
        if (record == null) throw new BusinessException(ResultCode.EXAM_RECORD_NOT_FOUND);

        // 加载考试信息
        Exam exam = examMapper.selectById(record.getExamId());
        ensureCanAccessRecord(record, exam, userId);
        record.setExam(exam);

        // 加载答题详情（含题目）
        List<ExamAnswerDetail> details = answerDetailMapper.selectWithQuestionByRecordId(recordId);
        // 未提交时隐藏正确答案
        if (!canTeacherReviewRecord(record, exam, userId) && record.getStatus() < 2) {
            details.forEach(d -> {
                if (d.getQuestion() != null) {
                    d.getQuestion().setAnswer(null);
                    d.getQuestion().setExplanation(null);
                }
            });
        }
        record.setAnswerDetails(details);
        return record;
    }

    @Override
    @Transactional
    public ExamAnswerDetail manualGradeDetail(Long recordId, Long detailId, ManualGradeRequest request, Long userId) {
        ExamRecord record = recordMapper.selectById(recordId);
        if (record == null) {
            throw new BusinessException(ResultCode.EXAM_RECORD_NOT_FOUND);
        }
        Exam exam = examMapper.selectById(record.getExamId());
        if (!canTeacherReviewRecord(record, exam, userId)) {
            throw new BusinessException(ResultCode.FORBIDDEN);
        }

        ExamAnswerDetail detail = answerDetailMapper.selectById(detailId);
        if (detail == null || !recordId.equals(detail.getRecordId())) {
            throw new BusinessException(ResultCode.NOT_FOUND.getCode(), "答题详情不存在");
        }

        List<ExamAnswerDetail> details = answerDetailMapper.selectWithQuestionByRecordId(recordId);
        ExamAnswerDetail target = details.stream()
                .filter(x -> detailId.equals(x.getId()))
                .findFirst()
                .orElseThrow(() -> new BusinessException(ResultCode.NOT_FOUND.getCode(), "答题详情不存在"));

        BigDecimal maxScore = target.getQuestion() != null && target.getQuestion().getScore() != null
                ? target.getQuestion().getScore()
                : BigDecimal.TEN;
        BigDecimal newScore = request.getScore();
        if (newScore.compareTo(BigDecimal.ZERO) < 0 || newScore.compareTo(maxScore) > 0) {
            throw new BusinessException(ResultCode.PARAM_ERROR.getCode(), "分数必须在 0 到题目满分之间");
        }

        target.setScore(newScore);
        target.setTeacherComment(request.getTeacherComment());
        target.setGradingStatus(2);
        target.setIsCorrect(newScore.compareTo(maxScore) >= 0 ? 1 : (newScore.compareTo(BigDecimal.ZERO) <= 0 ? 0 : 2));
        answerDetailMapper.updateById(target);

        recalculateRecordScore(recordId);
        return answerDetailMapper.selectWithQuestionByRecordId(recordId).stream()
                .filter(x -> detailId.equals(x.getId()))
                .findFirst()
                .orElse(target);
    }

    @Override
    public List<ExamRecord> listMyRecords(Long studentId) {
        List<ExamRecord> records = recordMapper.selectByStudentId(studentId);
        // 加载每条记录对应的考试信息
        records.forEach(r -> {
            Exam exam = examMapper.selectById(r.getExamId());
            r.setExam(exam);
        });
        return records;
    }

    @Override
    public void reportCheat(Long recordId, Long studentId) {
        recordMapper.update(null, new LambdaUpdateWrapper<ExamRecord>()
                .eq(ExamRecord::getId, recordId)
                .eq(ExamRecord::getStudentId, studentId)
                .setSql("cheat_count = cheat_count + 1"));
    }

    // ===== 私有方法 =====

    private void updateExamStatus(Exam exam) {
        LocalDateTime now = LocalDateTime.now();
        int newStatus;
        if (now.isBefore(exam.getStartTime())) {
            newStatus = 0; // 未开始
        } else if (now.isAfter(exam.getEndTime())) {
            newStatus = 2; // 已结束
        } else {
            newStatus = 1; // 进行中
        }
        if (newStatus != exam.getStatus()) {
            exam.setStatus(newStatus);
            examMapper.updateStatus(exam.getId(), newStatus);
        }
    }

    private BigDecimal getQuestionScore(Long recordId, Long questionId, Long paperId) {
        // 从 paper_question 获取分值
        var wrapper = new com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper<PaperQuestion>()
                .eq(PaperQuestion::getPaperId, paperId)
                .eq(PaperQuestion::getQuestionId, questionId);
        PaperQuestion pq = paperQuestionMapper.selectOne(wrapper);
        if (pq != null && pq.getScore() != null) return pq.getScore();
        return BigDecimal.valueOf(5);
    }

    private void bindExamStudents(Long examId, ExamCreateRequest req) {
        if ("import".equalsIgnoreCase(req.getScopeType())) {
            List<Long> ids = req.getStudentIds();
            if (ids == null || ids.isEmpty()) {
                throw new BusinessException(ResultCode.PARAM_ERROR.getCode(), "按名单导入时 studentIds 不能为空");
            }
            for (Long sid : ids.stream().filter(x -> x != null).distinct().toList()) {
                SysUser u = userMapper.selectById(sid);
                if (u == null || u.getDeleted() != 0 || !"STUDENT".equals(u.getRole())) continue;
                ExamStudent es = new ExamStudent();
                es.setExamId(examId);
                es.setStudentId(u.getId());
                es.setStudentName(u.getRealName());
                es.setStudentNo(u.getUsername());
                es.setStatus(0);
                examStudentMapper.insert(es);
            }
            return;
        }

        // 默认按班级
        if (req.getClassId() == null) {
            throw new BusinessException(ResultCode.PARAM_ERROR.getCode(), "按班级发布时 classId 不能为空");
        }
        List<SysUser> students = userMapper.selectList(new com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper<SysUser>()
                .eq(SysUser::getDeleted, 0)
                .eq(SysUser::getRole, "STUDENT")
                .inSql(SysUser::getId, "SELECT student_id FROM class_student WHERE class_id = " + req.getClassId()));

        for (SysUser u : students) {
            ExamStudent es = new ExamStudent();
            es.setExamId(examId);
            es.setStudentId(u.getId());
            es.setStudentName(u.getRealName());
            es.setStudentNo(u.getUsername());
            es.setStatus(0);
            examStudentMapper.insert(es);
        }
    }

    private void ensureTeacherCanAccess(Long ownerId, Long userId) {
        if (userId == null) {
            throw new BusinessException(ResultCode.FORBIDDEN);
        }
        var user = userMapper.selectById(userId);
        if (user != null && "ADMIN".equals(user.getRole())) {
            return;
        }
        if (ownerId != null && ownerId.equals(userId)) {
            return;
        }
        throw new BusinessException(ResultCode.FORBIDDEN);
    }

    private boolean isAdmin(Long userId) {
        if (userId == null) {
            return false;
        }
        var user = userMapper.selectById(userId);
        return user != null && "ADMIN".equals(user.getRole());
    }

    private void ensureCanAccessRecord(ExamRecord record, Exam exam, Long userId) {
        if (record == null) {
            throw new BusinessException(ResultCode.EXAM_RECORD_NOT_FOUND);
        }
        if (userId == null) {
            throw new BusinessException(ResultCode.FORBIDDEN);
        }
        if (record.getStudentId() != null && record.getStudentId().equals(userId)) {
            return;
        }
        if (canTeacherReviewRecord(record, exam, userId)) {
            return;
        }
        throw new BusinessException(ResultCode.FORBIDDEN);
    }

    private boolean canTeacherReviewRecord(ExamRecord record, Exam exam, Long userId) {
        if (userId == null) {
            return false;
        }
        var user = userMapper.selectById(userId);
        if (user == null) {
            return false;
        }
        if ("ADMIN".equals(user.getRole())) {
            return true;
        }
        return "TEACHER".equals(user.getRole())
                && exam != null
                && exam.getTeacherId() != null
                && exam.getTeacherId().equals(userId);
    }

    private void recalculateRecordScore(Long recordId) {
        List<ExamAnswerDetail> all = answerDetailMapper.selectWithQuestionByRecordId(recordId);
        BigDecimal objectiveScore = BigDecimal.ZERO;
        BigDecimal subjectiveScore = BigDecimal.ZERO;
        boolean allSubjectiveGraded = true;

        for (ExamAnswerDetail detail : all) {
            if (detail.getQuestion() == null) {
                continue;
            }
            BigDecimal detailScore = detail.getScore() != null ? detail.getScore() : BigDecimal.ZERO;
            if (detail.getQuestion().getType() == 5) {
                subjectiveScore = subjectiveScore.add(detailScore);
                if (detail.getGradingStatus() == null || detail.getGradingStatus() == 0) {
                    allSubjectiveGraded = false;
                }
            } else {
                objectiveScore = objectiveScore.add(detailScore);
            }
        }

        ExamRecord record = recordMapper.selectById(recordId);
        if (record != null) {
            record.setObjectiveScore(objectiveScore);
            record.setSubjectiveScore(subjectiveScore);
            record.setScore(objectiveScore.add(subjectiveScore));
            boolean hasSubjective = all.stream().anyMatch(d -> d.getQuestion() != null && d.getQuestion().getType() == 5);
            if (!hasSubjective) {
                record.setStatus(record.getStatus() != null && record.getStatus() >= 2 ? 3 : record.getStatus());
            } else {
                record.setStatus(allSubjectiveGraded ? 3 : 2);
            }
            recordMapper.updateById(record);
            mistakeBookService.collectFromRecord(recordId, record.getStudentId());
        }
    }

    private FillBlankResult gradeFillBlankQuestion(String studentAnswer, String correctAnswer, BigDecimal totalScore) {
        List<List<String>> correctGroups = parseFillBlankCorrectGroups(correctAnswer);
        List<String> studentGroups = parseFillBlankStudentAnswers(studentAnswer);

        if (correctGroups.isEmpty()) {
            return new FillBlankResult(0, BigDecimal.ZERO);
        }

        int totalBlanks = correctGroups.size();
        int matched = 0;
        for (int i = 0; i < totalBlanks; i++) {
            String studentValue = i < studentGroups.size() ? normalizeBlankValue(studentGroups.get(i)) : "";
            if (studentValue.isEmpty()) {
                continue;
            }
            List<String> correctValues = correctGroups.get(i).stream()
                    .map(this::normalizeBlankValue)
                    .filter(StringUtils::hasText)
                    .distinct()
                    .toList();
            if (correctValues.contains(studentValue)) {
                matched++;
            }
        }

        if (matched <= 0) {
            return new FillBlankResult(0, BigDecimal.ZERO);
        }
        if (matched >= totalBlanks) {
            return new FillBlankResult(1, totalScore);
        }
        BigDecimal score = totalScore.multiply(BigDecimal.valueOf(matched))
                .divide(BigDecimal.valueOf(totalBlanks), 1, java.math.RoundingMode.HALF_UP);
        return new FillBlankResult(2, score);
    }

    private List<List<String>> parseFillBlankCorrectGroups(String answer) {
        List<String> groups = splitBlankGroups(answer);
        List<List<String>> result = new ArrayList<>();
        for (String group : groups) {
            List<String> options = splitBlankOptions(group).stream()
                    .map(this::normalizeBlankValue)
                    .filter(StringUtils::hasText)
                    .distinct()
                    .collect(Collectors.toList());
            if (!options.isEmpty()) {
                result.add(options);
            }
        }
        return result;
    }

    private List<String> parseFillBlankStudentAnswers(String answer) {
        return splitBlankGroups(answer).stream()
                .map(this::normalizeBlankValue)
                .filter(Objects::nonNull)
                .collect(Collectors.toList());
    }

    private List<String> splitBlankGroups(String answer) {
        if (!StringUtils.hasText(answer)) {
            return List.of();
        }
        String normalized = answer.trim();
        if (normalized.startsWith("[") && normalized.endsWith("]")) {
            try {
                var mapper = new com.fasterxml.jackson.databind.ObjectMapper();
                var node = mapper.readTree(normalized);
                if (node.isArray()) {
                    List<String> values = new ArrayList<>();
                    node.forEach(item -> values.add(item.isTextual() ? item.asText() : item.toString()));
                    return values;
                }
            } catch (Exception ignored) {
            }
        }
        if (normalized.contains(";;")) {
            return java.util.Arrays.stream(normalized.split("\\s*;;\\s*")).toList();
        }
        if (normalized.contains("；；")) {
            return java.util.Arrays.stream(normalized.split("\\s*；；\\s*")).toList();
        }
        if (normalized.contains("\n")) {
            return normalized.lines().map(String::trim).filter(StringUtils::hasText).toList();
        }
        return List.of(normalized);
    }

    private List<String> splitBlankOptions(String group) {
        if (!StringUtils.hasText(group)) {
            return List.of();
        }
        if (group.contains("|") || group.contains("｜")) {
            return java.util.Arrays.stream(group.split("\\s*[|｜]\\s*")).toList();
        }
        if (group.contains("/")) {
            return java.util.Arrays.stream(group.split("\\s*/\\s*")).toList();
        }
        return List.of(group);
    }

    private String normalizeBlankValue(String value) {
        if (!StringUtils.hasText(value)) {
            return "";
        }
        return value.trim()
                .replace("，", ",")
                .replace("。", ".")
                .replace("；", ";")
                .replace("：", ":")
                .replaceAll("\\s+", "")
                .toLowerCase();
    }

    private record FillBlankResult(int isCorrect, BigDecimal score) {
    }
}
