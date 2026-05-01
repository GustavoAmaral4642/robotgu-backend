package com.robot.chat.gu.interfaces.rest;

import com.robot.chat.gu.application.conversation.*;
import com.robot.chat.gu.domain.Conversation;
import com.robot.chat.gu.domain.Message;
import com.robot.chat.gu.interfaces.rest.dto.*;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.stream.Collectors;

@Slf4j
@RestController
@RequestMapping("/conversations")
@RequiredArgsConstructor
public class ConversationController {

    private final CreateConversationUseCase createConversationUseCase;
    private final ListConversationsUseCase listConversationsUseCase;
    private final GetConversationUseCase getConversationUseCase;
    private final DeleteConversationUseCase deleteConversationUseCase;
    private final SendMessageUseCase sendMessageUseCase;

    /**
     * POST /conversations - Criar nova conversa
     */
    @PostMapping
    public ResponseEntity<?> createConversation(@RequestBody CreateConversationRequest request) {
        try {
            log.info("Criando nova conversa: '{}'", request.title());

            Conversation conversation = createConversationUseCase.execute(request.title());

            ConversationResponse response = new ConversationResponse(
                    conversation.getId(),
                    conversation.getTitle(),
                    conversation.getCreatedAt(),
                    conversation.getLastMessageAt(),
                    conversation.getMessageCount()
            );

            return ResponseEntity.status(HttpStatus.CREATED).body(response);

        } catch (Exception e) {
            log.error("Erro ao criar conversa: {}", e.getMessage(), e);
            return ResponseEntity.internalServerError()
                    .body(java.util.Map.of("error", e.getMessage()));
        }
    }

    /**
     * GET /conversations - Listar todas as conversas
     */
    @GetMapping
    public ResponseEntity<?> listConversations(@RequestParam(required = false) String title) {
        try {
            List<Conversation> conversations = title != null && !title.isBlank()
                    ? listConversationsUseCase.executeByTitle(title)
                    : listConversationsUseCase.execute();

            List<ConversationResponse> response = conversations.stream()
                    .map(conv -> new ConversationResponse(
                            conv.getId(),
                            conv.getTitle(),
                            conv.getCreatedAt(),
                            conv.getLastMessageAt(),
                            conv.getMessageCount()
                    ))
                    .collect(Collectors.toList());

            log.info("Retornando {} conversas", response.size());
            return ResponseEntity.ok(response);

        } catch (Exception e) {
            log.error("Erro ao listar conversas: {}", e.getMessage(), e);
            return ResponseEntity.internalServerError()
                    .body(java.util.Map.of("error", e.getMessage()));
        }
    }

    /**
     * GET /conversations/{id} - Buscar conversa com todas as mensagens
     */
    @GetMapping("/{id}")
    public ResponseEntity<?> getConversation(@PathVariable Long id) {
        try {
            log.info("Buscando conversa {}", id);

            Conversation conversation = getConversationUseCase.execute(id);

            List<ConversationDetailResponse.MessageResponse> messages = conversation.getMessages().stream()
                    .map(msg -> new ConversationDetailResponse.MessageResponse(
                            msg.getId(),
                            msg.getRole().name().toLowerCase(),
                            msg.getContent(),
                            msg.getCreatedAt()
                    ))
                    .collect(Collectors.toList());

            ConversationDetailResponse response = new ConversationDetailResponse(
                    conversation.getId(),
                    conversation.getTitle(),
                    conversation.getCreatedAt(),
                    conversation.getUpdatedAt(),
                    messages
            );

            return ResponseEntity.ok(response);

        } catch (IllegalArgumentException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body(java.util.Map.of("error", e.getMessage()));
        } catch (Exception e) {
            log.error("Erro ao buscar conversa: {}", e.getMessage(), e);
            return ResponseEntity.internalServerError()
                    .body(java.util.Map.of("error", e.getMessage()));
        }
    }

    /**
     * POST /conversations/{id}/messages - Enviar mensagem (e receber resposta da IA)
     */
    @PostMapping("/{id}/messages")
    public ResponseEntity<?> sendMessage(
            @PathVariable Long id,
            @RequestBody SendMessageRequest request
    ) {
        try {
            log.info("Enviando mensagem para conversa {}: {}", id, request.content());

            Message response = sendMessageUseCase.execute(id, request.content());

            MessageResponseDto responseDto = new MessageResponseDto(
                    response.getId(),
                    response.getRole().name().toLowerCase(),
                    response.getContent(),
                    response.getCreatedAt()
            );

            return ResponseEntity.status(HttpStatus.CREATED).body(responseDto);

        } catch (IllegalArgumentException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body(java.util.Map.of("error", e.getMessage()));
        } catch (Exception e) {
            log.error("Erro ao enviar mensagem: {}", e.getMessage(), e);
            return ResponseEntity.internalServerError()
                    .body(java.util.Map.of("error", e.getMessage()));
        }
    }

    /**
     * DELETE /conversations/{id} - Deletar conversa
     */
    @DeleteMapping("/{id}")
    public ResponseEntity<?> deleteConversation(@PathVariable Long id) {
        try {
            log.info("Deletando conversa {}", id);
            deleteConversationUseCase.execute(id);
            return ResponseEntity.noContent().build();

        } catch (Exception e) {
            log.error("Erro ao deletar conversa: {}", e.getMessage(), e);
            return ResponseEntity.internalServerError()
                    .body(java.util.Map.of("error", e.getMessage()));
        }
    }
}

