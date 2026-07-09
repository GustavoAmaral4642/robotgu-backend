package com.robot.chat.gu.infrastructure.persistence;

import com.robot.chat.gu.domain.Memory;
import com.robot.chat.gu.domain.MemoryRepository;
import com.robot.chat.gu.infrastructure.persistence.jpa.JpaMemoryRepository;
import com.robot.chat.gu.infrastructure.persistence.mapper.MemoryMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
@RequiredArgsConstructor
public class SqliteMemoryRepository implements MemoryRepository {

    private final JpaMemoryRepository jpaMemoryRepository;
    private final MemoryMapper memoryMapper;

    @Override
    public void save(Memory memory) {
        jpaMemoryRepository.save(memoryMapper.toEntity(memory));
    }

    @Override
    public List<Memory> searchBySubject(String subject) {
        return jpaMemoryRepository
                .findBySubjectContainingIgnoreCase(subject)
                .stream()
                .map(memoryMapper::toDomain)
                .toList();
    }

    @Override
    public List<Memory> findAll() {
        return jpaMemoryRepository
                .findAll()
                .stream()
                .map(memoryMapper::toDomain)
                .toList();
    }

    @Override
    public List<String> findAllSubjects() {
        return jpaMemoryRepository.findDistinctSubjects();
    }

    @Override
    public List<Memory> searchByKeywords(String subject, List<String> keywords) {
        // Garante que sempre temos 5 keywords (preenche com vazias se necessário)
        String k1 = keywords.size() > 0 ? keywords.get(0) : "";
        String k2 = keywords.size() > 1 ? keywords.get(1) : "";
        String k3 = keywords.size() > 2 ? keywords.get(2) : "";
        String k4 = keywords.size() > 3 ? keywords.get(3) : "";
        String k5 = keywords.size() > 4 ? keywords.get(4) : "";

        return jpaMemoryRepository
                .searchByKeywords(subject, k1, k2, k3, k4, k5)
                .stream()
                .map(memoryMapper::toDomain)
                .toList();
    }

    @Override
    public List<Memory> findByIdIn(List<Long> ids) {
        if (ids == null || ids.isEmpty()) {
            return List.of();
        }

        return jpaMemoryRepository
                .findByIdInOrderByCreatedAtDesc(ids)
                .stream()
                .map(memoryMapper::toDomain)
                .toList();
    }
}