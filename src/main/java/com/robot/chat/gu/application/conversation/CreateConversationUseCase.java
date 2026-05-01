package com.robot.chat.gu.application.conversation;

import com.robot.chat.gu.domain.Conversation;
import com.robot.chat.gu.domain.ConversationRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;

@Slf4j
@Service
@RequiredArgsConstructor
public class CreateConversationUseCase {
    
    private final ConversationRepository repository;
    
    public Conversation execute(String title) {
        log.info("Criando nova conversa com título: '{}'", title);
        
        Conversation conversation = Conversation.builder()
                .title(title)
                .createdAt(LocalDateTime.now())
                .updatedAt(LocalDateTime.now())
                .build();
        
        Conversation saved = repository.save(conversation);
        log.info("Conversa criada com ID: {}", saved.getId());
        
        return saved;
    }
}

