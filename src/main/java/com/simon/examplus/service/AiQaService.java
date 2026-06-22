package com.simon.examplus.service;

import com.simon.examplus.dto.ai.ChatRequest;
import com.simon.examplus.dto.ai.CreateSessionRequest;
import com.simon.examplus.entity.AiQaMessage;
import com.simon.examplus.entity.AiQaSession;
import java.util.List;

public interface AiQaService {
    AiQaSession createSession(CreateSessionRequest req, Long studentId);
    AiQaMessage chat(ChatRequest req, Long studentId);
    List<AiQaSession> listSessions(Long studentId);
    AiQaSession getSessionWithMessages(Long sessionId, Long studentId);
}
