package com.robot.chat.gu.application.conversation;

import com.robot.chat.gu.domain.Conversation;
import com.robot.chat.gu.domain.ConversationRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.util.List;

@Slf4j
@Service
@RequiredArgsConstructor
public class ListConversationsUseCase {
    
    private final ConversationRepository repository;
    
    public List<Conversation> execute() {
        log.info("Listando todas as conversas");
        return repository.findAll();
    }
    
    public List<Conversation> executeByTitle(String title) {
        log.info("Buscando conversas com título contendo: '{}'", title);
        return repository.findByTitleContaining(title);
    }
}

