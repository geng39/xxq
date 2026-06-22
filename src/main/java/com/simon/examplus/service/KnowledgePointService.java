package com.simon.examplus.service;

import com.simon.examplus.dto.knowledge.KnowledgePointCreateRequest;
import com.simon.examplus.entity.KnowledgePoint;

import java.util.List;

public interface KnowledgePointService {

    List<String> listSubjects();

    List<KnowledgePoint> list(String subject, Long userId);

    KnowledgePoint create(KnowledgePointCreateRequest req, Long userId);

    KnowledgePoint update(Long id, KnowledgePointCreateRequest req, Long userId);

    void delete(Long id, Long userId);
}
