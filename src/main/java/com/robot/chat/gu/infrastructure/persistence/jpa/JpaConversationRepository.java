package com.robot.chat.gu.infrastructure.persistence.jpa;

import com.robot.chat.gu.infrastructure.persistence.entity.ConversationEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface JpaConversationRepository extends JpaRepository<ConversationEntity, Long> {
    List<ConversationEntity> findByTitleContainingIgnoreCase(String title);
}

