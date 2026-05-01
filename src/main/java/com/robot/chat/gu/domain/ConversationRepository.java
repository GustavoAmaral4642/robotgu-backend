package com.robot.chat.gu.domain;

import java.util.List;
import java.util.Optional;

/**
 * Porta (interface) para repositório de conversas
 */
public interface ConversationRepository {
    Conversation save(Conversation conversation);
    Optional<Conversation> findById(Long id);
    List<Conversation> findAll();
    List<Conversation> findByTitleContaining(String title);
    void deleteById(Long id);
}

