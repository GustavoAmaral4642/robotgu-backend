package com.robot.chat.gu.application.conversation;

import com.robot.chat.gu.domain.AIClient;
import com.robot.chat.gu.domain.Message;
import com.robot.chat.gu.domain.MessageRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;

@Slf4j
@Service
@RequiredArgsConstructor
public class SendMessageUseCase {

    private final MessageRepository messageRepository;
    private final AIClient aiClient;

    public Message execute(Long conversationId, String userMessage) {
        log.info("Enviando mensagem para conversa {}: {}", conversationId, userMessage);

        // Salvar mensagem do usuário
        Message userMsg = Message.builder()
                .conversationId(conversationId)
                .role(Message.MessageRole.USER)
                .content(userMessage)
                .createdAt(LocalDateTime.now())
                .build();

        messageRepository.save(userMsg);
        log.info("Mensagem do usuário salva");

        // Buscar contexto (mensagens anteriores da conversa)
        List<Message> previousMessages = messageRepository.findByConversationId(conversationId);

        // Montar prompt com contexto
        StringBuilder context = new StringBuilder();
        context.append("Responda em Markdown (use ##, listas, ```código).\n\n");

        if (!previousMessages.isEmpty()) {
            context.append("Contexto da conversa:\n");
            // Últimas 5 mensagens
            previousMessages.stream()
                    .skip(Math.max(0, previousMessages.size() - 10))
                    .forEach(msg -> {
                        String role = msg.getRole() == Message.MessageRole.USER ? "Usuário" : "Assistente";
                        context.append(role).append(": ").append(msg.getContent()).append("\n");
                    });
            context.append("\n");
        }

        context.append("Pergunta atual: ").append(userMessage);

        // Chamar IA
        log.info("Chamando IA para conversa {}...", conversationId);
        String aiResponse = aiClient.ask(context.toString());
        log.info("Resposta recebida da IA");

        // Salvar resposta da IA
        Message assistantMsg = Message.builder()
                .conversationId(conversationId)
                .role(Message.MessageRole.ASSISTANT)
                .content(aiResponse)
                .createdAt(LocalDateTime.now())
                .build();

        Message savedResponse = messageRepository.save(assistantMsg);
        log.info("Resposta da IA salva");

        return savedResponse;
    }
}

