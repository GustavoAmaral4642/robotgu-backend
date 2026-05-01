package com.robot.chat.gu.infrastructure.persistence.mapper;

import com.robot.chat.gu.domain.Message;
import com.robot.chat.gu.infrastructure.persistence.entity.MessageEntity;
import org.springframework.stereotype.Component;

@Component
public class MessageMapper {

    public Message toDomain(MessageEntity entity) {
        return Message.builder()
                .id(entity.getId())
                .conversationId(entity.getConversation() != null ? entity.getConversation().getId() : null)
                .role(Message.MessageRole.valueOf(entity.getRole().name()))
                .content(entity.getContent())
                .createdAt(entity.getCreatedAt())
                .build();
    }

    public MessageEntity toEntity(Message domain) {
        return MessageEntity.builder()
                .id(domain.getId())
                .role(MessageEntity.MessageRole.valueOf(domain.getRole().name()))
                .content(domain.getContent())
                .createdAt(domain.getCreatedAt())
                .build();
    }
}

