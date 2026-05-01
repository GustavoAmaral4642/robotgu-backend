package com.robot.chat.gu.application.conversation;

import com.robot.chat.gu.domain.Conversation;
import com.robot.chat.gu.domain.ConversationRepository;
import com.robot.chat.gu.domain.Message;
import com.robot.chat.gu.domain.MessageRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.util.List;

@Slf4j
@Service
@RequiredArgsConstructor
public class GetConversationUseCase {
    
    private final ConversationRepository conversationRepository;
    private final MessageRepository messageRepository;
    
    public Conversation execute(Long conversationId) {
        log.info("Buscando conversa com ID: {}", conversationId);
        
        Conversation conversation = conversationRepository.findById(conversationId)
                .orElseThrow(() -> new IllegalArgumentException("Conversa não encontrada: " + conversationId));
        
        // Buscar mensagens
        List<Message> messages = messageRepository.findByConversationId(conversationId);
        messages.forEach(conversation::addMessage);
        
        log.info("Conversa encontrada com {} mensagens", messages.size());
        return conversation;
    }
}

