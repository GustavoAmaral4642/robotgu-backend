package com.robot.chat.gu.infrastructure.persistence.mapper;

import com.robot.chat.gu.domain.Memory;
import com.robot.chat.gu.infrastructure.persistence.entity.MemoryEntity;
import org.springframework.stereotype.Component;

@Component
public class MemoryMapper {

    public Memory toDomain(MemoryEntity entity) {
        return Memory.builder()
                .id(entity.getId())
                .subject(entity.getSubject())
                .question(entity.getQuestion())
                .answer(entity.getAnswer())
                .createdAt(entity.getCreatedAt())
                .build();
    }

    public MemoryEntity toEntity(Memory domain) {
        return MemoryEntity.builder()
                .id(domain.getId())
                .subject(domain.getSubject())
                .question(domain.getQuestion())
                .answer(domain.getAnswer())
                .createdAt(domain.getCreatedAt())
                .build();
    }
}

