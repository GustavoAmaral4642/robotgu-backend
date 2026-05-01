package com.robot.chat.gu.domain;

import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

/**
 * Entidade de domínio: Conversa
 * Agrupa mensagens relacionadas (igual ChatGPT)
 */
@Getter
@Builder
public class Conversation {
    private Long id;
    private String title;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
    
    @Builder.Default
    private List<Message> messages = new ArrayList<>();
    
    public void addMessage(Message message) {
        this.messages.add(message);
    }
    
    public int getMessageCount() {
        return messages.size();
    }
    
    public LocalDateTime getLastMessageAt() {
        if (messages.isEmpty()) {
            return createdAt;
        }
        return messages.get(messages.size() - 1).getCreatedAt();
    }
}

