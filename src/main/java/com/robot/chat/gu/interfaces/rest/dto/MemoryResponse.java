package com.robot.chat.gu.interfaces.rest.dto;

import java.time.LocalDateTime;

public record MemoryResponse(
        Long id,
        String subject,
        String question,
        String answer,
        LocalDateTime createdAt
) {
}

