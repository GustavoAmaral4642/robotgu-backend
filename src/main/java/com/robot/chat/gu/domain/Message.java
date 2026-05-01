package com.robot.chat.gu.domain;

import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;

/**
 * Entidade de domínio: Mensagem
 * Representa uma mensagem individual dentro de uma conversa
 */
@Getter
@Builder
public class Message {
    private Long id;
    private Long conversationId;
    private MessageRole role;
    private String content;
    private LocalDateTime createdAt;
    
    public enum MessageRole {
        USER,
        ASSISTANT
    }
}

