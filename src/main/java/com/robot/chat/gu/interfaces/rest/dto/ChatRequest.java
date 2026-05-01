package com.robot.chat.gu.interfaces.rest.dto;

public record ChatRequest(
        String subject,
        String question,
        String keywords  // Opcional: palavras-chave separadas por espaço (ex: "SOLID princípios design")
) {
}