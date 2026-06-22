package com.simon.examplus.dto.exam;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class ExamCreateRequest {

    @NotBlank(message = "考试名称不能为空")
    private String title;

    @NotNull(message = "试卷不能为空")
    private Long paperId;

    /** 班级ID，scopeType=class时必填 */
    private Long classId;

    /** 参考范围：class/import */
    private String scopeType = "class";

    /** scopeType=import 时传入学生ID列表 */
    private java.util.List<Long> studentIds;

    @NotNull(message = "开始时间不能为空")
    private LocalDateTime startTime;

    @NotNull(message = "结束时间不能为空")
    private LocalDateTime endTime;

    @NotNull(message = "考试时长不能为空")
    private Integer duration;

    private Integer antiCheat = 1;
    private Integer shuffleQuestion = 0;
    private Integer shuffleOption = 0;
    private String description;
}
