package com.simon.examplus.service;

import com.simon.examplus.entity.MistakeBook;
import java.util.List;

public interface MistakeBookService {
    List<MistakeBook> listByStudent(Long studentId);
    void add(Long studentId, Long questionId, Long examId);
    void updateMastery(Long id, Integer status, Long studentId);
    void delete(Long id, Long studentId);
    /** 从答卷记录自动收录错题 */
    void collectFromRecord(Long recordId, Long studentId);
}
