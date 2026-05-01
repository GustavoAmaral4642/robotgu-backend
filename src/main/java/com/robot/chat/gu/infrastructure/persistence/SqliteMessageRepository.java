package com.robot.chat.gu.infrastructure.persistence;

import com.robot.chat.gu.domain.Message;
import com.robot.chat.gu.domain.MessageRepository;
import com.robot.chat.gu.infrastructure.persistence.entity.ConversationEntity;
import com.robot.chat.gu.infrastructure.persistence.jpa.JpaConversationRepository;
import com.robot.chat.gu.infrastructure.persistence.jpa.JpaMessageRepository;
import com.robot.chat.gu.infrastructure.persistence.mapper.MessageMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Repository
@RequiredArgsConstructor
public class SqliteMessageRepository implements MessageRepository {

    private final JpaMessageRepository jpaRepository;
    private final JpaConversationRepository conversationRepository;
    private final MessageMapper mapper;

    @Override
    public Message save(Message message) {
        var entity = mapper.toEntity(message);

        // Associar à conversa
        if (message.getConversationId() != null) {
            ConversationEntity conversation = conversationRepository.findById(message.getConversationId())
                    .orElseThrow(() -> new IllegalArgumentException("Conversa não encontrada: " + message.getConversationId()));
            entity.setConversation(conversation);
        }

        var saved = jpaRepository.save(entity);
        return mapper.toDomain(saved);
    }

    @Override
    public Optional<Message> findById(Long id) {
        return jpaRepository.findById(id)
                .map(mapper::toDomain);
    }

    @Override
    public List<Message> findByConversationId(Long conversationId) {
        return jpaRepository.findByConversationIdOrderByCreatedAtAsc(conversationId).stream()
                .map(mapper::toDomain)
                .collect(Collectors.toList());
    }

    @Override
    public void deleteById(Long id) {
        jpaRepository.deleteById(id);
    }
}

