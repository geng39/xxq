package com.simon.examplus.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.simon.examplus.common.ResultCode;
import com.simon.examplus.entity.ExamAnswerDetail;
import com.simon.examplus.entity.MistakeBook;
import com.simon.examplus.exception.BusinessException;
import com.simon.examplus.mapper.ExamAnswerDetailMapper;
import com.simon.examplus.mapper.ExamRecordMapper;
import com.simon.examplus.mapper.MistakeBookMapper;
import com.simon.examplus.service.MistakeBookService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Slf4j
@Service
@RequiredArgsConstructor
public class MistakeBookServiceImpl implements MistakeBookService {

    private final MistakeBookMapper mistakeBookMapper;
    private final ExamAnswerDetailMapper answerDetailMapper;
    private final ExamRecordMapper recordMapper;

    @Override
    public List<MistakeBook> listByStudent(Long studentId) {
        return mistakeBookMapper.selectWithQuestionByStudentId(studentId);
    }

    @Override
    @Transactional
    public void add(Long studentId, Long questionId, Long examId) {
        // 已存在则不重复添加
        LambdaQueryWrapper<MistakeBook> wrapper = new LambdaQueryWrapper<MistakeBook>()
                .eq(MistakeBook::getStudentId, studentId)
                .eq(MistakeBook::getQuestionId, questionId)
                .eq(MistakeBook::getDeleted, 0);
        if (mistakeBookMapper.selectCount(wrapper) > 0) return;

        MistakeBook mb = new MistakeBook();
        mb.setStudentId(studentId);
        mb.setQuestionId(questionId);
        mb.setExamId(examId);
        mb.setMasteryStatus(0);
        mb.setRedoCount(0);
        mistakeBookMapper.insert(mb);
    }

    @Override
    public void updateMastery(Long id, Integer status, Long studentId) {
        MistakeBook mb = mistakeBookMapper.selectById(id);
        if (mb == null || !mb.getStudentId().equals(studentId)) {
            throw new BusinessException(ResultCode.FORBIDDEN);
        }
        mb.setMasteryStatus(status);
        mistakeBookMapper.updateById(mb);
    }

    @Override
    public void delete(Long id, Long studentId) {
        MistakeBook mb = mistakeBookMapper.selectById(id);
        if (mb == null || !mb.getStudentId().equals(studentId)) {
            throw new BusinessException(ResultCode.FORBIDDEN);
        }
        mistakeBookMapper.deleteById(id);
    }

    @Override
    @Transactional
    public void collectFromRecord(Long recordId, Long studentId) {
        // 查找答错的题目
        var record = recordMapper.selectById(recordId);
        if (record == null || !record.getStudentId().equals(studentId)) {
            throw new BusinessException(ResultCode.FORBIDDEN);
        }
        List<ExamAnswerDetail> details = answerDetailMapper.selectWithQuestionByRecordId(recordId);
        for (ExamAnswerDetail detail : details) {
            if (detail.getIsCorrect() != null && detail.getIsCorrect() == 0) {
                try {
                    add(studentId, detail.getQuestionId(), record.getExamId());
                } catch (Exception e) {
                    log.warn("收录错题失败: questionId={}", detail.getQuestionId());
                }
            }
        }
    }
}
