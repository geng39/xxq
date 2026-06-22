package com.simon.examplus.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.simon.examplus.common.ResultCode;
import com.simon.examplus.dto.ai.ChatRequest;
import com.simon.examplus.dto.ai.CreateSessionRequest;
import com.simon.examplus.entity.AiQaMessage;
import com.simon.examplus.entity.AiQaSession;
import com.simon.examplus.entity.Question;
import com.simon.examplus.exception.BusinessException;
import com.simon.examplus.mapper.AiQaMessageMapper;
import com.simon.examplus.mapper.AiQaSessionMapper;
import com.simon.examplus.mapper.QuestionMapper;
import com.simon.examplus.service.AiQaService;
import com.simon.examplus.service.AiService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class AiQaServiceImpl implements AiQaService {

    private final AiQaSessionMapper sessionMapper;
    private final AiQaMessageMapper messageMapper;
    private final QuestionMapper questionMapper;
    private final AiService aiService;

    @Override
    @Transactional
    public AiQaSession createSession(CreateSessionRequest req, Long studentId) {
        AiQaSession session = new AiQaSession();
        session.setStudentId(studentId);
        session.setQuestionId(req.getQuestionId());
        session.setTitle(req.getTitle() != null && !req.getTitle().isBlank()
                ? req.getTitle() : "新对话");
        session.setStatus(1);
        sessionMapper.insert(session);
        session.setMessages(new ArrayList<>());

        // 如果关联了题目，自动发送第一条消息
        if (req.getQuestionId() != null) {
            Question q = questionMapper.selectById(req.getQuestionId());
            if (q != null) {
                String initMsg = String.format("老师，我对这道题有疑问：\n%s\n请帮我解析一下。", q.getTitle());
                ChatRequest cr = new ChatRequest();
                cr.setSessionId(session.getId());
                cr.setMessage(initMsg);
                AiQaMessage reply = chat(cr, studentId);
                session.getMessages().add(reply);
            }
        }
        return session;
    }

    @Override
    @Transactional
    public AiQaMessage chat(ChatRequest req, Long studentId) {
        AiQaSession session = sessionMapper.selectById(req.getSessionId());
        if (session == null || !session.getStudentId().equals(studentId)) {
            throw new BusinessException(ResultCode.FORBIDDEN);
        }

        // 保存用户消息
        AiQaMessage userMsg = new AiQaMessage();
        userMsg.setSessionId(req.getSessionId());
        userMsg.setRole("user");
        userMsg.setContent(req.getMessage());
        messageMapper.insert(userMsg);

        // 构建对话历史 (最近10条)
        List<AiQaMessage> history = messageMapper.selectBySessionId(req.getSessionId());
        List<Map<String, String>> messages = new ArrayList<>();
        int start = Math.max(0, history.size() - 10);
        for (int i = start; i < history.size(); i++) {
            AiQaMessage m = history.get(i);
            messages.add(Map.of("role", m.getRole(), "content", m.getContent()));
        }

        // 调用AI
        String systemPrompt = """
                你是一位专业的 AI 答疑助教，帮助学生解答考试相关问题。请遵循以下规则：
                1. 回答要条理清晰，适当使用 Markdown 格式（标题、列表、加粗）
                2. 涉及代码或公式时，使用代码块格式
                3. 解题时分步骤说明，标注关键知识点
                4. 语言简洁准确，避免冗余；适当举例帮助理解
                5. 若问题超出考试范围，礼貌提示并引导回到学习内容
                """;
        String reply = aiService.chat(messages, systemPrompt);

        // 保存AI回复
        AiQaMessage aiMsg = new AiQaMessage();
        aiMsg.setSessionId(req.getSessionId());
        aiMsg.setRole("assistant");
        aiMsg.setContent(reply);
        messageMapper.insert(aiMsg);

        return aiMsg;
    }

    @Override
    public List<AiQaSession> listSessions(Long studentId) {
        return sessionMapper.selectList(
                new LambdaQueryWrapper<AiQaSession>()
                        .eq(AiQaSession::getStudentId, studentId)
                        .orderByDesc(AiQaSession::getUpdateTime)
        );
    }

    @Override
    public AiQaSession getSessionWithMessages(Long sessionId, Long studentId) {
        AiQaSession session = sessionMapper.selectById(sessionId);
        if (session == null || !session.getStudentId().equals(studentId)) {
            throw new BusinessException(ResultCode.FORBIDDEN);
        }
        session.setMessages(messageMapper.selectBySessionId(sessionId));
        return session;
    }
}
