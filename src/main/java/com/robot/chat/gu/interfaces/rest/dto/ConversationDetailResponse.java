package com.robot.chat.gu.interfaces.rest.dto;

import java.time.LocalDateTime;
import java.util.List;

public record ConversationDetailResponse(
        Long id,
        String title,
        LocalDateTime createdAt,
        LocalDateTime updatedAt,
        List<MessageResponse> messages
) {    public record MessageResponse(
            Long id,
            String role,
            String content,
            LocalDateTime createdAt
    ) {
    }
}

