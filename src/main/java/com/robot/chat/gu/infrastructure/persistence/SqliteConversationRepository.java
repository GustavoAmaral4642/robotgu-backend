package com.robot.chat.gu.infrastructure.persistence;

import com.robot.chat.gu.domain.Conversation;
import com.robot.chat.gu.domain.ConversationRepository;
import com.robot.chat.gu.infrastructure.persistence.jpa.JpaConversationRepository;
import com.robot.chat.gu.infrastructure.persistence.mapper.ConversationMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Repository
@RequiredArgsConstructor
public class SqliteConversationRepository implements ConversationRepository {
    
    private final JpaConversationRepository jpaRepository;
    private final ConversationMapper mapper;
    
    @Override
    public Conversation save(Conversation conversation) {
        var entity = mapper.toEntity(conversation);
        var saved = jpaRepository.save(entity);
        return mapper.toDomain(saved);
    }
    
    @Override
    public Optional<Conversation> findById(Long id) {
        return jpaRepository.findById(id)
                .map(mapper::toDomain);
    }
    
    @Override
    public List<Conversation> findAll() {
        return jpaRepository.findAll().stream()
                .map(mapper::toDomain)
                .collect(Collectors.toList());
    }
    
    @Override
    public List<Conversation> findByTitleContaining(String title) {
        return jpaRepository.findByTitleContainingIgnoreCase(title).stream()
                .map(mapper::toDomain)
                .collect(Collectors.toList());
    }
    
    @Override
    public void deleteById(Long id) {
        jpaRepository.deleteById(id);
    }
}

