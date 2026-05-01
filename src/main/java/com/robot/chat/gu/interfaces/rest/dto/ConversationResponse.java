package com.robot.chat.gu.interfaces.rest.dto;

import java.time.LocalDateTime;

public record ConversationResponse(
        Long id,
        String title,
        LocalDateTime createdAt,
        LocalDateTime lastMessageAt,
        int messageCount
) {
}

