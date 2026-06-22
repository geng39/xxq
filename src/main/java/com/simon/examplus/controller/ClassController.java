package com.simon.examplus.controller;

import com.simon.examplus.common.Result;
import com.simon.examplus.dto.clazz.ClassCreateRequest;
import com.simon.examplus.entity.EduClass;
import com.simon.examplus.entity.SysUser;
import com.simon.examplus.service.ClassService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpHeaders;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.List;
import java.util.Map;

@Tag(name = "班级管理")
@RestController
@RequestMapping("/class")
@RequiredArgsConstructor
public class ClassController {

    private final ClassService classService;

    @Operation(summary = "查询我的班级列表")
    @GetMapping("/list")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<List<EduClass>> list(@AuthenticationPrincipal Long userId) {
        return Result.success(classService.listByTeacher(userId));
    }

    @Operation(summary = "创建班级")
    @PostMapping
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<EduClass> create(@Valid @RequestBody ClassCreateRequest req,
                                   @AuthenticationPrincipal Long userId) {
        return Result.success(classService.create(req, userId));
    }

    @Operation(summary = "修改班级")
    @PutMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<EduClass> update(@PathVariable("id") Long id,
                                   @Valid @RequestBody ClassCreateRequest req,
                                   @AuthenticationPrincipal Long userId) {
        return Result.success(classService.update(id, req, userId));
    }

    @Operation(summary = "删除班级")
    @DeleteMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<Void> delete(@PathVariable("id") Long id,
                               @AuthenticationPrincipal Long userId) {
        classService.delete(id, userId);
        return Result.success();
    }

    @Operation(summary = "查询班级学生列表")
    @GetMapping("/{id}/students")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<List<SysUser>> students(@PathVariable("id") Long id,
                                          @AuthenticationPrincipal Long userId) {
        return Result.success(classService.getStudents(id, userId));
    }

    @Operation(summary = "手动添加学生（按用户ID列表）")
    @PostMapping("/{id}/students")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<Void> addStudents(@PathVariable("id") Long id,
                                    @RequestBody Map<String, List<Long>> body,
                                    @AuthenticationPrincipal Long userId) {
        classService.addStudents(id, body.get("studentIds"), userId);
        return Result.success();
    }

    @Operation(summary = "Excel 批量导入学生")
    @PostMapping("/{id}/students/import")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<Integer> importStudents(@PathVariable("id") Long id,
                                          @RequestParam("file") MultipartFile file,
                                          @AuthenticationPrincipal Long userId) {
        int count = classService.importStudents(id, file, userId);
        return Result.success("成功导入 " + count + " 名学生", count);
    }

    @Operation(summary = "移除班级学生")
    @DeleteMapping("/{id}/students/{studentId}")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public Result<Void> removeStudent(@PathVariable("id") Long id,
                                      @PathVariable("studentId") Long studentId,
                                      @AuthenticationPrincipal Long userId) {
        classService.removeStudent(id, studentId, userId);
        return Result.success();
    }

    @Operation(summary = "下载导入模板")
    @GetMapping("/students/template")
    @PreAuthorize("hasAnyRole('ADMIN','TEACHER')")
    public void downloadTemplate(HttpServletResponse response) throws IOException {
        byte[] data = classService.downloadTemplate();
        response.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
        response.setHeader(HttpHeaders.CONTENT_DISPOSITION,
                "attachment; filename=\"student_import_template.xlsx\"; filename*=UTF-8''student_import_template.xlsx");
        response.setContentLength(data.length);
        response.getOutputStream().write(data);
        response.getOutputStream().flush();
    }
}
