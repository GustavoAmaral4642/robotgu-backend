package com.robot.chat.gu.interfaces.rest.dto;

import java.time.LocalDateTime;

public record MessageResponseDto(
        Long id,
        String role,
        String content,
        LocalDateTime createdAt
) {
}

