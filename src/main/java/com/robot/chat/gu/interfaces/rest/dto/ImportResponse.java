package com.robot.chat.gu.interfaces.rest.dto;

import java.util.List;

public record ImportResponse(
        int totalConversations,
        int totalMessages,
        int memoriesImported,
        int duplicatesSkipped,
        long importDurationMs,
        List<String> subjectsCreated,
        List<ImportError> errors
) {
    public record ImportError(
            int conversationIndex,
            String error
    ) {}
}

