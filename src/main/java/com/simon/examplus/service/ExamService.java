package com.simon.examplus.service;

import com.simon.examplus.dto.exam.ExamCreateRequest;
import com.simon.examplus.dto.exam.ManualGradeRequest;
import com.simon.examplus.dto.exam.SaveAnswerRequest;
import com.simon.examplus.entity.ExamAnswerDetail;
import com.simon.examplus.entity.Exam;
import com.simon.examplus.entity.ExamRecord;

import java.util.List;
import java.util.Map;

public interface ExamService {

    // ===== 教师端 =====
    List<Exam> listByTeacher(Long teacherId);
    Exam getDetail(Long id, Long teacherId);
    Exam create(ExamCreateRequest req, Long teacherId);
    void update(Long id, ExamCreateRequest req, Long teacherId);
    void delete(Long id, Long teacherId);
    /** 手动开始/结束考试 */
    void updateStatus(Long id, Integer status, Long teacherId);
    /** 查看考试监控（答题人数、已提交人数等） */
    Map<String, Object> getMonitor(Long examId, Long teacherId);
    List<ExamRecord> listRecords(Long examId, Long teacherId);

    // ===== 学生端 =====
    List<Exam> listAvailable(Long studentId);
    /** 进入考试，创建或返回答卷记录 */
    ExamRecord startExam(Long examId, Long studentId, String ip);
    /** 自动保存答案 */
    void saveAnswers(SaveAnswerRequest req, Long studentId);
    /** 提交答卷，进行客观题批改 */
    ExamRecord submitExam(Long recordId, SaveAnswerRequest req, Long studentId);
    /** 获取答卷详情（含题目+答案+批改结果） */
    ExamRecord getRecordDetail(Long recordId, Long userId);
    ExamAnswerDetail manualGradeDetail(Long recordId, Long detailId, ManualGradeRequest request, Long userId);
    /** 查询学生自己的所有答卷记录 */
    List<ExamRecord> listMyRecords(Long studentId);
    /** 上报切屏次数 */
    void reportCheat(Long recordId, Long studentId);
}
