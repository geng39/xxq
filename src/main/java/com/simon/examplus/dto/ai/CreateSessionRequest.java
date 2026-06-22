package com.simon.examplus.dto.ai;

import lombok.Data;

@Data
public class CreateSessionRequest {
    private String title;
    private Long questionId;
}
