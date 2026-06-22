package com.simon.examplus.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.simon.examplus.common.ResultCode;
import com.simon.examplus.dto.clazz.ClassCreateRequest;
import com.simon.examplus.entity.ClassStudent;
import com.simon.examplus.entity.EduClass;
import com.simon.examplus.entity.SysUser;
import com.simon.examplus.exception.BusinessException;
import com.simon.examplus.mapper.ClassStudentMapper;
import com.simon.examplus.mapper.EduClassMapper;
import com.simon.examplus.mapper.SysUserMapper;
import com.simon.examplus.service.ClassService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.ByteArrayOutputStream;
import java.time.LocalDateTime;
import java.util.*;

@Slf4j
@Service
@RequiredArgsConstructor
public class ClassServiceImpl implements ClassService {

    private final EduClassMapper classMapper;
    private final ClassStudentMapper classStudentMapper;
    private final SysUserMapper userMapper;

    @Override
    public List<EduClass> listByTeacher(Long teacherId) {
        boolean isAdmin = isAdmin(teacherId);
        List<EduClass> classes = classMapper.selectList(
                new LambdaQueryWrapper<EduClass>()
                        .eq(!isAdmin, EduClass::getTeacherId, teacherId)
                        .eq(EduClass::getDeleted, 0)
                        .orderByDesc(EduClass::getCreateTime)
        );
        classes.forEach(c -> c.setStudentCount(classStudentMapper.countByClassId(c.getId())));
        return classes;
    }

    @Override
    @Transactional
    public EduClass create(ClassCreateRequest req, Long teacherId) {
        EduClass c = new EduClass();
        c.setClassName(req.getClassName());
        c.setClassCode(req.getClassCode() != null && !req.getClassCode().isBlank()
                ? req.getClassCode()
                : "CLS-" + System.currentTimeMillis());
        c.setTeacherId(teacherId);
        c.setGrade(req.getGrade());
        c.setDescription(req.getDescription());
        c.setStudentCount(0);
        classMapper.insert(c);
        return c;
    }

    @Override
    @Transactional
    public EduClass update(Long id, ClassCreateRequest req, Long teacherId) {
        EduClass c = getAndCheck(id, teacherId);
        c.setClassName(req.getClassName());
        if (req.getClassCode() != null && !req.getClassCode().isBlank()) {
            c.setClassCode(req.getClassCode());
        }
        c.setGrade(req.getGrade());
        c.setDescription(req.getDescription());
        classMapper.updateById(c);
        return c;
    }

    @Override
    @Transactional
    public void delete(Long id, Long teacherId) {
        EduClass c = getAndCheck(id, teacherId);
        classMapper.deleteById(c.getId());
        classStudentMapper.delete(
                new LambdaQueryWrapper<ClassStudent>().eq(ClassStudent::getClassId, id)
        );
    }

    @Override
    public List<SysUser> getStudents(Long classId, Long teacherId) {
        getAndCheck(classId, teacherId);
        return classStudentMapper.selectStudentsByClassId(classId);
    }

    @Override
    @Transactional
    public void addStudents(Long classId, List<Long> studentIds, Long teacherId) {
        getAndCheck(classId, teacherId);
        doAddStudents(classId, studentIds);
    }

    @Override
    @Transactional
    public int importStudents(Long classId, MultipartFile file, Long teacherId) {
        getAndCheck(classId, teacherId);
        List<Long> ids = new ArrayList<>();
        try (Workbook wb = WorkbookFactory.create(file.getInputStream())) {
            Sheet sheet = wb.getSheetAt(0);
            for (int i = 1; i <= sheet.getLastRowNum(); i++) {
                Row row = sheet.getRow(i);
                if (row == null) continue;
                Cell cell = row.getCell(0);
                if (cell == null) continue;
                Long uid = parseLong(cell);
                if (uid != null) ids.add(uid);
            }
        } catch (Exception e) {
            throw new BusinessException(ResultCode.PARAM_ERROR.getCode(), "Excel 解析失败：" + e.getMessage());
        }
        if (ids.isEmpty()) return 0;
        return doAddStudents(classId, ids);
    }

    @Override
    @Transactional
    public void removeStudent(Long classId, Long studentId, Long teacherId) {
        getAndCheck(classId, teacherId);
        classStudentMapper.delete(
                new LambdaQueryWrapper<ClassStudent>()
                        .eq(ClassStudent::getClassId, classId)
                        .eq(ClassStudent::getStudentId, studentId)
        );
        syncCount(classId);
    }

    @Override
    public byte[] downloadTemplate() {
        try (XSSFWorkbook wb = new XSSFWorkbook();
             ByteArrayOutputStream out = new ByteArrayOutputStream()) {
            Sheet sheet = wb.createSheet("学生名单");

            // 标题行样式
            CellStyle headStyle = wb.createCellStyle();
            Font font = wb.createFont();
            font.setBold(true);
            headStyle.setFont(font);
            headStyle.setFillForegroundColor(IndexedColors.LIGHT_BLUE.getIndex());
            headStyle.setFillPattern(FillPatternType.SOLID_FOREGROUND);

            Row head = sheet.createRow(0);
            Cell c0 = head.createCell(0);
            c0.setCellValue("用户ID（必填）");
            c0.setCellStyle(headStyle);
            Cell c1 = head.createCell(1);
            c1.setCellValue("用户名（仅供参考，不导入）");
            c1.setCellStyle(headStyle);

            // 示例行
            Row ex = sheet.createRow(1);
            ex.createCell(0).setCellValue(3);
            ex.createCell(1).setCellValue("student01");

            sheet.setColumnWidth(0, 4000);
            sheet.setColumnWidth(1, 8000);

            wb.write(out);
            return out.toByteArray();
        } catch (Exception e) {
            throw new RuntimeException("模板生成失败", e);
        }
    }

    // ===== 私有辅助 =====

    private EduClass getAndCheck(Long classId, Long teacherId) {
        EduClass c = classMapper.selectById(classId);
        if (c == null || c.getDeleted() == 1) {
            throw new BusinessException(ResultCode.NOT_FOUND.getCode(), "班级不存在");
        }
        // ADMIN 跳过
        SysUser user = userMapper.selectById(teacherId);
        if (user != null && "ADMIN".equals(user.getRole())) return c;
        if (!c.getTeacherId().equals(teacherId)) {
            throw new BusinessException(ResultCode.FORBIDDEN);
        }
        return c;
    }

    /** 批量添加学生，跳过不存在或已在班级的，返回成功数 */
    private int doAddStudents(Long classId, List<Long> studentIds) {
        // 过滤出 STUDENT 角色且存在的用户
        List<SysUser> users = userMapper.selectList(
                new LambdaQueryWrapper<SysUser>()
                        .in(SysUser::getId, studentIds)
                        .eq(SysUser::getRole, "STUDENT")
                        .eq(SysUser::getDeleted, 0)
        );
        // 已在班级的
        Set<Long> existing = new HashSet<>();
        classStudentMapper.selectList(
                new LambdaQueryWrapper<ClassStudent>().eq(ClassStudent::getClassId, classId)
        ).forEach(cs -> existing.add(cs.getStudentId()));

        int count = 0;
        for (SysUser u : users) {
            if (existing.contains(u.getId())) continue;
            ClassStudent cs = new ClassStudent();
            cs.setClassId(classId);
            cs.setStudentId(u.getId());
            cs.setJoinTime(LocalDateTime.now());
            classStudentMapper.insert(cs);
            count++;
        }
        syncCount(classId);
        return count;
    }

    private void syncCount(Long classId) {
        int cnt = classStudentMapper.countByClassId(classId);
        EduClass c = classMapper.selectById(classId);
        if (c != null) {
            c.setStudentCount(cnt);
            classMapper.updateById(c);
        }
    }

    private Long parseLong(Cell cell) {
        try {
            if (cell.getCellType() == CellType.NUMERIC) {
                return (long) cell.getNumericCellValue();
            } else if (cell.getCellType() == CellType.STRING) {
                String v = cell.getStringCellValue().trim();
                if (!v.isEmpty()) return Long.parseLong(v);
            }
        } catch (Exception ignored) {}
        return null;
    }

    private boolean isAdmin(Long userId) {
        if (userId == null) return false;
        SysUser user = userMapper.selectById(userId);
        return user != null && "ADMIN".equals(user.getRole());
    }
}
