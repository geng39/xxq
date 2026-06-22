package com.simon.examplus.service;

import com.simon.examplus.dto.clazz.ClassCreateRequest;
import com.simon.examplus.entity.EduClass;
import com.simon.examplus.entity.SysUser;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

public interface ClassService {

    List<EduClass> listByTeacher(Long teacherId);

    EduClass create(ClassCreateRequest req, Long teacherId);

    EduClass update(Long id, ClassCreateRequest req, Long teacherId);

    void delete(Long id, Long teacherId);

    List<SysUser> getStudents(Long classId, Long teacherId);

    void addStudents(Long classId, List<Long> studentIds, Long teacherId);

    /** Excel 批量导入，返回成功导入人数 */
    int importStudents(Long classId, MultipartFile file, Long teacherId);

    void removeStudent(Long classId, Long studentId, Long teacherId);

    /** 下载导入模板 */
    byte[] downloadTemplate();
}
