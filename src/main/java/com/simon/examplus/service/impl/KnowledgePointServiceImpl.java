package com.simon.examplus.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.simon.examplus.common.ResultCode;
import com.simon.examplus.dto.knowledge.KnowledgePointCreateRequest;
import com.simon.examplus.entity.KnowledgePoint;
import com.simon.examplus.exception.BusinessException;
import com.simon.examplus.mapper.KnowledgePointMapper;
import com.simon.examplus.mapper.SysUserMapper;
import com.simon.examplus.service.KnowledgePointService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.util.List;

@Service
@RequiredArgsConstructor
public class KnowledgePointServiceImpl implements KnowledgePointService {

    private final KnowledgePointMapper knowledgePointMapper;
    private final SysUserMapper userMapper;

    @Override
    public List<String> listSubjects() {
        return knowledgePointMapper.selectList(
                new LambdaQueryWrapper<KnowledgePoint>()
                        .eq(KnowledgePoint::getDeleted, 0)
                        .select(KnowledgePoint::getSubject)
                        .groupBy(KnowledgePoint::getSubject)
                        .orderByAsc(KnowledgePoint::getSubject)
        ).stream().map(KnowledgePoint::getSubject).distinct().collect(java.util.stream.Collectors.toList());
    }

    @Override
    public List<KnowledgePoint> list(String subject, Long userId) {
        LambdaQueryWrapper<KnowledgePoint> wrapper = new LambdaQueryWrapper<KnowledgePoint>()
                .eq(KnowledgePoint::getDeleted, 0)
                .eq(StringUtils.hasText(subject), KnowledgePoint::getSubject, subject)
                .orderByAsc(KnowledgePoint::getSubject)
                .orderByAsc(KnowledgePoint::getName);
        return knowledgePointMapper.selectList(wrapper);
    }

    @Override
    @Transactional
    public KnowledgePoint create(KnowledgePointCreateRequest req, Long userId) {
        KnowledgePoint kp = new KnowledgePoint();
        kp.setSubject(req.getSubject());
        kp.setName(req.getName());
        kp.setDescription(req.getDescription());
        kp.setStatus(req.getStatus() == null ? 1 : req.getStatus());
        kp.setCreatorId(userId);
        knowledgePointMapper.insert(kp);
        return kp;
    }

    @Override
    @Transactional
    public KnowledgePoint update(Long id, KnowledgePointCreateRequest req, Long userId) {
        KnowledgePoint kp = knowledgePointMapper.selectById(id);
        if (kp == null) throw new BusinessException(ResultCode.NOT_FOUND);
        ensureCanAccess(kp.getCreatorId(), userId);
        kp.setSubject(req.getSubject());
        kp.setName(req.getName());
        kp.setDescription(req.getDescription());
        kp.setStatus(req.getStatus() == null ? kp.getStatus() : req.getStatus());
        knowledgePointMapper.updateById(kp);
        return kp;
    }

    @Override
    @Transactional
    public void delete(Long id, Long userId) {
        KnowledgePoint kp = knowledgePointMapper.selectById(id);
        if (kp == null) throw new BusinessException(ResultCode.NOT_FOUND);
        ensureCanAccess(kp.getCreatorId(), userId);
        knowledgePointMapper.deleteById(id);
    }

    private void ensureCanAccess(Long ownerId, Long userId) {
        if (userId == null) throw new BusinessException(ResultCode.FORBIDDEN);
        var user = userMapper.selectById(userId);
        if (user != null && "ADMIN".equals(user.getRole())) return;
        if (ownerId != null && ownerId.equals(userId)) return;
        throw new BusinessException(ResultCode.FORBIDDEN);
    }
}
