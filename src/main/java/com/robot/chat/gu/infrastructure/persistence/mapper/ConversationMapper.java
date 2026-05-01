package com.robot.chat.gu.infrastructure.persistence.mapper;

import com.robot.chat.gu.domain.Conversation;
import com.robot.chat.gu.infrastructure.persistence.entity.ConversationEntity;
import org.springframework.stereotype.Component;

import java.util.stream.Collectors;

@Component
public class ConversationMapper {
    
    private final MessageMapper messageMapper;
    
    public ConversationMapper(MessageMapper messageMapper) {
        this.messageMapper = messageMapper;
    }
    
    public Conversation toDomain(ConversationEntity entity) {
        return Conversation.builder()
                .id(entity.getId())
                .title(entity.getTitle())
                .createdAt(entity.getCreatedAt())
                .updatedAt(entity.getUpdatedAt())
                .messages(entity.getMessages().stream()
                        .map(messageMapper::toDomain)
                        .collect(Collectors.toList()))
                .build();
    }
    
    public ConversationEntity toEntity(Conversation domain) {
        return ConversationEntity.builder()
                .id(domain.getId())
                .title(domain.getTitle())
                .createdAt(domain.getCreatedAt())
                .updatedAt(domain.getUpdatedAt())
                .build();
    }
}

