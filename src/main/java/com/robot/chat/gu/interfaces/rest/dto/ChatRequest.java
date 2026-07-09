package com.robot.chat.gu.interfaces.rest.dto;

import java.util.List;

public record ChatRequest(
        String subject,
        String question,
        String keywords,  // Opcional: palavras-chave separadas por espaço (ex: "SOLID princípios design")
        List<Long> selectedConversationIds  // Opcional: IDs das conversas para usar como contexto (seleção manual)
) {
}