package com.robot.chat.gu.infrastructure.chatgpt;

import com.robot.chat.gu.interfaces.rest.dto.ImportRequest;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.util.*;
import java.util.stream.StreamSupport;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;

/**
 * Serviço para converter exports do ChatGPT para formato ImportRequest.
 * Suporta AMBOS os formatos:
 * - Formato ChatGPT original (com mapping complexo)
 * - Formato simplificado (já convertido)
 */
@Slf4j
@Service
public class ChatGPTImportService {

    private final ObjectMapper objectMapper = new ObjectMapper();

    /**
     * Detecta automaticamente o formato e converte para ImportRequest.
     *
     * @param rawJson JSON recebido do frontend
     * @return ImportRequest padronizado
     */
    public ImportRequest convertToImportRequest(String rawJson) {
        try {
            JsonNode rootNode = objectMapper.readTree(rawJson);

            // Caso 1: Já está no formato correto com "conversations"
            if (rootNode.has("conversations")) {
                log.info("Formato detectado: Simplificado (já convertido)");
                return objectMapper.treeToValue(rootNode, ImportRequest.class);
            }

            // Caso 2: Array direto do ChatGPT
            if (rootNode.isArray()) {
                log.info("Formato detectado: ChatGPT Export (formato original)");
                return convertChatGPTFormat(rootNode);
            }

            // Caso 3: Objeto único (uma conversa só)
            if (rootNode.has("mapping")) {
                log.info("Formato detectado: ChatGPT Single Conversation");
                List<ImportRequest.ChatGPTConversation> conversations = Arrays.asList(
                        convertSingleConversation(rootNode)
                );
                return new ImportRequest(conversations);
            }

            throw new IllegalArgumentException("Formato JSON não reconhecido. Esperado: array de conversas do ChatGPT ou formato {conversations:[...]}");

        } catch (Exception e) {
            log.error("Erro ao converter JSON: {}", e.getMessage(), e);
            throw new RuntimeException("Erro ao processar arquivo de importação: " + e.getMessage(), e);
        }
    }

    /**
     * Converte array de conversas do ChatGPT para ImportRequest.
     */
    private ImportRequest convertChatGPTFormat(JsonNode conversationsArray) {
        List<ImportRequest.ChatGPTConversation> conversations = new ArrayList<>();

        for (JsonNode convNode : conversationsArray) {
            try {
                ImportRequest.ChatGPTConversation converted = convertSingleConversation(convNode);
                if (converted != null && !converted.messages().isEmpty()) {
                    conversations.add(converted);
                }
            } catch (Exception e) {
                log.warn("Erro ao converter conversa {}: {}", convNode.path("id").asText(), e.getMessage());
            }
        }

        log.info("Conversões bem-sucedidas: {} de {} conversas", conversations.size(), conversationsArray.size());
        return new ImportRequest(conversations);
    }

    /**
     * Converte uma única conversa do ChatGPT.
     */
    private ImportRequest.ChatGPTConversation convertSingleConversation(JsonNode convNode) {
        String title = extractTitle(convNode);

        log.debug("convertSingleConversation: título='{}'", title);

        // Tenta extrair mensagens de diferentes formatos
        List<ImportRequest.ChatGPTConversation.Message> messages = null;

        // Formato 1: Tem campo "mapping" (export completo do ChatGPT)
        JsonNode mappingNode = convNode.path("mapping");
        log.debug("  -> mappingNode.isMissingNode()? {}", mappingNode.isMissingNode());
        log.debug("  -> mappingNode.isObject()? {}", mappingNode.isObject());
        log.debug("  -> mappingNode.size()? {}", mappingNode.size());

        if (!mappingNode.isMissingNode() && mappingNode.isObject()) {
            log.debug("  -> Extraindo mensagens do mapping...");
            List<ChatGPTMessage> chatGPTMessages = extractMessagesFromMapping(mappingNode);
            messages = chatGPTMessages.stream()
                    .map(msg -> new ImportRequest.ChatGPTConversation.Message(msg.role, msg.content))
                    .toList();
        }

        // Formato 2: Tem campo "messages" direto (formato simplificado)
        else if (convNode.has("messages") && convNode.path("messages").isArray()) {
            messages = extractMessagesFromArray(convNode.path("messages"));
        }

        // Formato 3: Tem campo "conversation" com mensagens
        else if (convNode.has("conversation") && convNode.path("conversation").has("messages")) {
            messages = extractMessagesFromArray(convNode.path("conversation").path("messages"));
        }

        // Se não conseguiu extrair mensagens de nenhum formato
        if (messages == null || messages.isEmpty()) {
            String convId = convNode.path("id").asText(convNode.path("conversation_id").asText("unknown"));
            log.warn("Conversa sem mensagens válidas ou formato desconhecido, pulando: {} (ID: {})", title, convId);
            return null;
        }

        return new ImportRequest.ChatGPTConversation(title, messages);
    }

    /**
     * Extrai mensagens de um array direto (formato simplificado).
     */
    private List<ImportRequest.ChatGPTConversation.Message> extractMessagesFromArray(JsonNode messagesArray) {
        List<ImportRequest.ChatGPTConversation.Message> messages = new ArrayList<>();

        for (JsonNode msgNode : messagesArray) {
            // Tenta extrair role e content de diferentes formatos
            String role = msgNode.path("role").asText(
                    msgNode.path("author").path("role").asText(null)
            );

            String content = null;

            // Tenta extrair conteúdo
            if (msgNode.has("content")) {
                JsonNode contentNode = msgNode.path("content");
                if (contentNode.isTextual()) {
                    content = contentNode.asText();
                } else if (contentNode.has("parts") && contentNode.path("parts").isArray()) {
                    StringBuilder sb = new StringBuilder();
                    for (JsonNode part : contentNode.path("parts")) {
                        if (part.isTextual()) {
                            sb.append(part.asText()).append("\n");
                        }
                    }
                    content = sb.toString().trim();
                } else if (contentNode.has("text")) {
                    content = contentNode.path("text").asText();
                }
            } else if (msgNode.has("text")) {
                content = msgNode.path("text").asText();
            }

            // Só adiciona se tiver role e content válidos
            if (role != null && !role.isBlank() && content != null && !content.isBlank()) {
                // Aceita apenas user e assistant
                if ("user".equals(role) || "assistant".equals(role)) {
                    messages.add(new ImportRequest.ChatGPTConversation.Message(role, content));
                }
            }
        }

        return messages;
    }

    /**
     * Extrai título da conversa (compatível com diferentes versões do export).
     */
    private String extractTitle(JsonNode convNode) {
        String title = convNode.path("title").asText(null);
        if (title != null && !title.isBlank()) {
            return title.trim();
        }

        // Fallback 1: pega primeira mensagem do usuário do mapping
        JsonNode mapping = convNode.path("mapping");
        if (!mapping.isMissingNode() && mapping.isObject()) {
            for (JsonNode node : mapping) {
                JsonNode message = node.path("message");
                if ("user".equals(message.path("author").path("role").asText())) {
                    JsonNode parts = message.path("content").path("parts");
                    if (parts.isArray() && parts.size() > 0) {
                        String firstMessage = parts.get(0).asText("");
                        return firstMessage.substring(0, Math.min(firstMessage.length(), 50));
                    }
                }
            }
        }

        // Fallback 2: pega primeira mensagem do array "messages"
        JsonNode messages = convNode.path("messages");
        if (messages.isArray() && messages.size() > 0) {
            for (JsonNode msg : messages) {
                if ("user".equals(msg.path("role").asText())) {
                    String content = extractContentFromMessage(msg);
                    if (content != null && !content.isBlank()) {
                        return content.substring(0, Math.min(content.length(), 50));
                    }
                }
            }
        }

        return "Conversa importada";
    }

    /**
     * Extrai conteúdo de uma mensagem (compatível com diferentes formatos).
     */
    private String extractContentFromMessage(JsonNode msgNode) {
        // Formato 1: content direto como string
        if (msgNode.has("content")) {
            JsonNode contentNode = msgNode.path("content");
            if (contentNode.isTextual()) {
                return contentNode.asText();
            }
            // Formato 2: content.parts
            if (contentNode.has("parts") && contentNode.path("parts").isArray()) {
                JsonNode parts = contentNode.path("parts");
                if (parts.size() > 0 && parts.get(0).isTextual()) {
                    return parts.get(0).asText();
                }
            }
            // Formato 3: content.text
            if (contentNode.has("text")) {
                return contentNode.path("text").asText();
            }
        }
        // Formato 4: text direto
        if (msgNode.has("text")) {
            return msgNode.path("text").asText();
        }
        return null;
    }

    /**
     * Extrai e ordena mensagens do mapping do ChatGPT.
     */
    private List<ChatGPTMessage> extractMessagesFromMapping(JsonNode mappingNode) {
        List<ChatGPTMessage> messages = new ArrayList<>();

        log.debug("Iniciando extração de mensagens. Tipo do mapping: {}", mappingNode.getNodeType());
        log.debug("Mapping é objeto? {}", mappingNode.isObject());
        log.debug("Mapping tem campos? {}", mappingNode.size());

        // Itera sobre todos os nós do mapping
        int nodeCount = 0;
        int processedMessages = 0;

        Iterator<Map.Entry<String, JsonNode>> fields = mappingNode.fields();
        while (fields.hasNext()) {
            Map.Entry<String, JsonNode> entry = fields.next();
            JsonNode node = entry.getValue();
            nodeCount++;

            log.debug("Processando nó {} do mapping (chave: {})", nodeCount, entry.getKey());

            JsonNode messageNode = node.path("message");
            if (messageNode.isMissingNode()) {
                log.debug("  -> Nó sem campo 'message', ignorando");
                continue;
            }

            String role = messageNode.path("author").path("role").asText(null);
            log.debug("  -> Role: {}", role);

            if (role == null || (!role.equals("user") && !role.equals("assistant"))) {
                log.debug("  -> Role inválido ou não é user/assistant, ignorando");
                continue;
            }

            // Extrai conteúdo (pode estar em "parts" ou "text")
            String content = extractContent(messageNode);
            log.debug("  -> Content extraído (primeiros 50 chars): {}",
                    content != null ? content.substring(0, Math.min(50, content.length())) : "null");

            if (content == null || content.isBlank()) {
                log.debug("  -> Content vazio ou nulo, ignorando");
                continue;
            }

            double createTime = messageNode.path("create_time").asDouble(0);
            log.debug("  -> CreateTime: {}", createTime);

            messages.add(new ChatGPTMessage(role, content, createTime));
            processedMessages++;
        }

        log.info("Extração concluída: {} nós processados, {} mensagens válidas extraídas", nodeCount, processedMessages);

        // Ordena por timestamp
        messages.sort(Comparator.comparingDouble(m -> m.createTime));

        return messages;
    }

    /**
     * Extrai conteúdo da mensagem (compatível com diferentes formatos).
     */
    private String extractContent(JsonNode messageNode) {
        JsonNode contentNode = messageNode.path("content");

        // Formato 1: content.parts (array)
        if (contentNode.has("parts") && contentNode.path("parts").isArray()) {
            StringBuilder content = new StringBuilder();
            for (JsonNode part : contentNode.path("parts")) {
                if (part.isTextual()) {
                    content.append(part.asText()).append("\n");
                } else if (part.isObject() && part.has("text")) {
                    content.append(part.path("text").asText()).append("\n");
                }
            }
            return content.toString().trim();
        }

        // Formato 2: content.text (string direto)
        if (contentNode.has("text")) {
            return contentNode.path("text").asText();
        }

        // Formato 3: content é string direto
        if (contentNode.isTextual()) {
            return contentNode.asText();
        }

        return null;
    }

    /**
     * Classe auxiliar para armazenar mensagens temporariamente.
     */
    private record ChatGPTMessage(String role, String content, double createTime) {}
}

