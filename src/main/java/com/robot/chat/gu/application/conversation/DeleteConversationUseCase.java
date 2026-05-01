package com.robot.chat.gu.application.conversation;

import com.robot.chat.gu.domain.ConversationRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

@Slf4j
@Service
@RequiredArgsConstructor
public class DeleteConversationUseCase {
    
    private final ConversationRepository repository;
    
    public void execute(Long conversationId) {
        log.info("Deletando conversa com ID: {}", conversationId);
        repository.deleteById(conversationId);
        log.info("Conversa {} deletada com sucesso", conversationId);
    }
}

