package com.robot.chat.gu.interfaces.rest.dto;

import java.time.LocalDateTime;

/**
 * DTO com resumo de uma conversa para seleção manual de contexto
 */
public record ConversationSummary(
        Long id,
        String question,
        String answerPreview,
        LocalDateTime createdAt,
        int characterCount
) {
    public static ConversationSummary fromMemory(com.robot.chat.gu.domain.Memory memory) {
        // Preview da resposta (primeiros 100 caracteres)
        String preview = memory.getAnswer();
        if (preview != null && preview.length() > 100) {
            preview = preview.substring(0, 100) + "...";
        }

        // Total de caracteres (pergunta + resposta)
        int totalChars =
            (memory.getQuestion() != null ? memory.getQuestion().length() : 0) +
            (memory.getAnswer() != null ? memory.getAnswer().length() : 0);

        return new ConversationSummary(
            memory.getId(),
            memory.getQuestion(),
            preview,
            memory.getCreatedAt(),
            totalChars
        );
    }
}

