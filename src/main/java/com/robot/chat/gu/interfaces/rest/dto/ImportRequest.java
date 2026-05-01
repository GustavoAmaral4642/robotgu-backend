package com.robot.chat.gu.interfaces.rest.dto;

import java.util.List;

public record ImportRequest(
        List<ChatGPTConversation> conversations
) {
    public record ChatGPTConversation(
            String title,
            List<Message> messages
    ) {
        public record Message(
                String role,
                String content
        ) {}
    }
}

