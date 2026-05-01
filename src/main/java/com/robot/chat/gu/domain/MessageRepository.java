package com.robot.chat.gu.domain;

import java.util.List;
import java.util.Optional;

/**
 * Porta (interface) para repositório de mensagens
 */
public interface MessageRepository {
    Message save(Message message);
    Optional<Message> findById(Long id);
    List<Message> findByConversationId(Long conversationId);
    void deleteById(Long id);
}

