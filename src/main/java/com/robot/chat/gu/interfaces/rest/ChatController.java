package com.robot.chat.gu.interfaces.rest;

import com.robot.chat.gu.application.memory.SaveMemoryUseCase;
import com.robot.chat.gu.application.memory.SearchMemoryUseCase;
import com.robot.chat.gu.domain.AIClient;
import com.robot.chat.gu.domain.Memory;
import com.robot.chat.gu.domain.MemoryRepository;
import com.robot.chat.gu.infrastructure.chatgpt.ChatGPTImportService;
import com.robot.chat.gu.interfaces.rest.dto.ChatRequest;
import com.robot.chat.gu.interfaces.rest.dto.ChatResponse;
import com.robot.chat.gu.interfaces.rest.dto.ImportRequest;
import com.robot.chat.gu.interfaces.rest.dto.ImportResponse;
import com.robot.chat.gu.interfaces.rest.dto.MemoryResponse;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.ArrayList;
import java.util.Map;
import java.util.HashMap;
import java.util.Arrays;
import java.util.stream.Collectors;
import java.time.LocalDateTime;

@Slf4j
@RestController
@RequestMapping("/chat")
@RequiredArgsConstructor
public class ChatController {

    private final SearchMemoryUseCase searchMemoryUseCase;
    private final SaveMemoryUseCase saveMemoryUseCase;
    private final AIClient aiClient;
    private final MemoryRepository memoryRepository;
    private final ChatGPTImportService chatGPTImportService;

    // Limite de caracteres para o contexto (evita prompts gigantes)
    private static final int MAX_CONTEXT_SIZE = 2000;

    /**
     * Monta o contexto a partir das memórias, respeitando limite de 2000 caracteres.
     * Para de adicionar memórias quando atingir o limite.
     *
     * @param memories lista de memórias (já limitada a 5 pelo SearchMemoryUseCase)
     * @return contexto formatado com contagem de memórias usadas
     */
    private ContextResult buildContext(List<Memory> memories) {
        if (memories == null || memories.isEmpty()) {
            return new ContextResult("", 0, 0);
        }

        StringBuilder context = new StringBuilder();
        int memoriesUsed = 0;
        int totalAvailable = memories.size();

        for (Memory memory : memories) {
            // Formata a memória
            String memoryText = String.format("Pergunta: %s%nResposta: %s%n%n",
                    memory.getQuestion(), memory.getAnswer());

            // Verifica se adicionar essa memória ultrapassaria o limite
            if (context.length() + memoryText.length() > MAX_CONTEXT_SIZE) {
                log.info("⚠️ Limite de contexto atingido ({} caracteres). Parando em {} de {} memórias.",
                        MAX_CONTEXT_SIZE, memoriesUsed, totalAvailable);
                break;
            }

            context.append(memoryText);
            memoriesUsed++;
        }

        return new ContextResult(context.toString(), memoriesUsed, totalAvailable);
    }

    /**
     * Resultado da construção do contexto
     */
    private record ContextResult(String text, int memoriesUsed, int totalAvailable) {}

    /**
     * DTO para resumo de uma conversa (seleção manual de contexto)
     */
    public record ConversationSummary(
            Long id,
            String question,
            String answerPreview,
            LocalDateTime createdAt,
            int characterCount
    ) {
        static ConversationSummary fromMemory(Memory memory) {
            // Preview da resposta (primeiros 100 caracteres)
            String preview = memory.getAnswer();
            if (preview != null && preview.length() > 100) {
                preview = preview.substring(0, 100) + "...";
            }

            // Total de caracteres (pergunta + resposta)
            int totalChars =
                (memory.getQuestion() != null ? memory.getQuestion().length() : 0) +
                (memory.getAnswer() != null ? memory.getAnswer().length() : 0);

            return new ConversationSummary(
                memory.getId(),
                memory.getQuestion(),
                preview,
                memory.getCreatedAt(),
                totalChars
            );
        }
    }

    /**
     * Response do endpoint /chat/history
     */
    public record HistoryResponse(
            String subject,
            int total,
            List<ConversationSummary> conversations
    ) {}

    /**
     * Lista conversas disponíveis para seleção manual de contexto
     */
    @GetMapping("/history/{subject}")
    public ResponseEntity<HistoryResponse> getConversationHistory(@PathVariable String subject) {
        log.info("Buscando histórico de conversas para subject: '{}'", subject);

        List<Memory> memories = memoryRepository.searchBySubject(subject);

        List<ConversationSummary> summaries = memories.stream()
                .map(ConversationSummary::fromMemory)
                .toList();

        HistoryResponse response = new HistoryResponse(subject, summaries.size(), summaries);

        log.info("Retornando {} conversas para subject '{}'", summaries.size(), subject);

        return ResponseEntity.ok(response);
    }

    @PostMapping
    public ResponseEntity<?> chat(
            @RequestBody ChatRequest request,
            @RequestParam(defaultValue = "false") boolean useGlobalContext
    ) {
        try {
            String subject = request.subject();
            boolean needsSubjectSuggestion = subject == null || subject.isBlank();

            log.info("Recebendo pergunta sobre '{}': {} [Contexto global: {}] [Auto-subject: {}]",
                    subject, request.question(), useGlobalContext, needsSubjectSuggestion);

            // 🧠 BUSCA INTELIGENTE POR KEYWORDS (se fornecidas)
            List<Memory> memories;

            if (useGlobalContext) {
                // Contexto global: busca todas mas limita a 5 mais recentes
                memories = memoryRepository.findAll().stream()
                        .sorted((m1, m2) -> {
                            if (m1.getCreatedAt() == null) return 1;
                            if (m2.getCreatedAt() == null) return -1;
                            return m2.getCreatedAt().compareTo(m1.getCreatedAt());
                        })
                        .limit(5)
                        .toList();
                log.info("Usando contexto GLOBAL (limitado a 5 mais recentes)");
            } else if (needsSubjectSuggestion) {
                // Sem subject: não busca contexto
                memories = List.of();
                log.info("Sem subject definido, pulando busca de contexto");
            } else if (request.selectedConversationIds() != null && !request.selectedConversationIds().isEmpty()) {
                // 🎯 SELEÇÃO MANUAL DE CONTEXTO (prioridade sobre keywords)
                memories = memoryRepository.findByIdIn(request.selectedConversationIds());
                log.info("👤 Seleção manual de contexto: {} IDs fornecidos → {} memórias encontradas",
                        request.selectedConversationIds().size(), memories.size());
            } else if (request.keywords() != null && !request.keywords().isBlank()) {
                // 🎯 BUSCA POR KEYWORDS FORNECIDAS PELO USUÁRIO
                List<String> keywords = Arrays.stream(request.keywords().split("\\s+"))
                        .filter(k -> !k.isBlank())
                        .limit(5)
                        .toList();

                memories = memoryRepository.searchByKeywords(subject, keywords);
                log.info("🧠 Busca inteligente com keywords fornecidas: {} → {} memórias encontradas",
                        keywords, memories.size());

                // Se não encontrou nada com keywords, usa busca normal
                if (memories.isEmpty()) {
                    memories = searchMemoryUseCase.execute(subject);
                    log.info("⚠️ Nenhuma memória encontrada por keywords, usando busca normal: {} memórias",
                            memories.size());
                }
            } else {
                // Busca normal: últimas memórias do subject
                memories = searchMemoryUseCase.execute(subject);
                log.info("Busca normal (sem keywords): {} memórias encontradas", memories.size());
            }

            log.info("Memórias encontradas: {} (contexto {})",
                    memories.size(), useGlobalContext ? "global" :
                    (request.selectedConversationIds() != null && !request.selectedConversationIds().isEmpty() ? "manual" :
                    (request.keywords() != null && !request.keywords().isBlank() ? "keywords" : "normal")));

            // 🎯 Monta contexto respeitando limite de 2000 caracteres
            // As memórias já vem limitadas a 5 pelo SearchMemoryUseCase e ordenadas por data DESC
            ContextResult contextResult = buildContext(memories);

            log.info("📊 Contexto montado: {} de {} memórias usadas ({} caracteres de {} max)",
                    contextResult.memoriesUsed(), contextResult.totalAvailable(),
                    contextResult.text().length(), MAX_CONTEXT_SIZE);

            // Prompt simplificado para evitar timeout
            String prompt = needsSubjectSuggestion ? """
                    Classifique o assunto (max 5 palavras) e responda em Markdown.
                    
                    Formato:
                    ASSUNTO: <assunto>
                    RESPOSTA: <resposta>
                    
                    Contexto:
                    %s
                    
                    Pergunta: %s
                    """.formatted(contextResult.text(), request.question())
                    : """
                    Responda em Markdown (use ##, listas, ```código).
                    
                    Contexto:
                    %s
                    
                    Pergunta: %s
                    """.formatted(contextResult.text(), request.question());

            // Log do tamanho do prompt
            int promptSize = prompt.length();
            int contextSize = contextResult.text().length();
            log.info("Tamanho do prompt: {} caracteres (contexto: {} chars, pergunta: {} chars)",
                    promptSize, contextSize, request.question().length());

            if (promptSize > 30000) {
                log.warn("⚠️ PROMPT MUITO GRANDE ({} chars) - pode causar timeout!", promptSize);
            }

            log.info("Chamando IA...");
            String answer = aiClient.ask(prompt);
            log.info("Resposta recebida da IA.");

            // Se IA sugeriu subject, extrair da resposta
            if (needsSubjectSuggestion) {
                try {
                    // Extrai "ASSUNTO: <texto>" (case-insensitive, permite até linha seguinte)
                    java.util.regex.Pattern pattern = java.util.regex.Pattern.compile(
                        "ASSUNTO:\\s*(.+?)(?=\\n\\s*\\n|\\n\\s*RESPOSTA:)",
                        java.util.regex.Pattern.CASE_INSENSITIVE | java.util.regex.Pattern.DOTALL
                    );
                    java.util.regex.Matcher matcher = pattern.matcher(answer);

                    if (matcher.find()) {
                        subject = matcher.group(1).trim();
                        log.info("IA sugeriu assunto: '{}'", subject);

                        // Remove parte "ASSUNTO: ..." da resposta
                        answer = answer.replaceFirst(
                            "(?i)ASSUNTO:\\s*.+?(?=\\n\\s*\\n|\\n\\s*RESPOSTA:)",
                            ""
                        ).trim();

                        // Remove marcador "RESPOSTA:" se existir
                        answer = answer.replaceFirst("(?i)^\\s*RESPOSTA:\\s*", "").trim();
                    } else {
                        subject = "geral";
                        log.warn("Não foi possível extrair assunto da resposta, usando 'geral'");
                    }
                } catch (Exception e) {
                    subject = "geral";
                    log.error("Erro ao extrair assunto, usando 'geral': {}", e.getMessage());
                }
            }

            Memory memory = Memory.builder()
                    .subject(subject)
                    .question(request.question())
                    .answer(answer)
                    .build();

            saveMemoryUseCase.execute(memory);
            log.info("Memória salva com sucesso com subject '{}'", subject);

            return ResponseEntity.ok(new ChatResponse(answer));

        } catch (Exception e) {
            log.error("Erro ao processar chat: {}", e.getMessage(), e);
            return ResponseEntity.internalServerError()
                    .body(java.util.Map.of("error", e.getMessage()));
        }
    }

    @GetMapping("/search")
    public ResponseEntity<?> searchMemories(@RequestParam String subject) {
        try {
            log.info("Buscando memórias sobre: {}", subject);

            List<Memory> memories = searchMemoryUseCase.execute(subject);

            List<MemoryResponse> response = memories.stream()
                    .map(memory -> new MemoryResponse(
                            memory.getId(),
                            memory.getSubject(),
                            memory.getQuestion(),
                            memory.getAnswer(),
                            memory.getCreatedAt()
                    ))
                    .collect(Collectors.toList());

            log.info("Encontradas {} memórias sobre '{}'", response.size(), subject);

            return ResponseEntity.ok(response);

        } catch (Exception e) {
            log.error("Erro ao buscar memórias: {}", e.getMessage(), e);
            return ResponseEntity.internalServerError()
                    .body(java.util.Map.of("error", e.getMessage()));
        }
    }

    @GetMapping("/memories")
    public ResponseEntity<?> getAllMemories() {
        try {
            log.info("Listando todas as memórias");

            List<Memory> memories = memoryRepository.findAll();

            List<MemoryResponse> response = memories.stream()
                    .map(memory -> new MemoryResponse(
                            memory.getId(),
                            memory.getSubject(),
                            memory.getQuestion(),
                            memory.getAnswer(),
                            memory.getCreatedAt()
                    ))
                    .collect(Collectors.toList());

            log.info("Total de {} memórias encontradas", response.size());

            return ResponseEntity.ok(response);

        } catch (Exception e) {
            log.error("Erro ao listar memórias: {}", e.getMessage(), e);
            return ResponseEntity.internalServerError()
                    .body(java.util.Map.of("error", e.getMessage()));
        }
    }

    @GetMapping("/subjects")
    public ResponseEntity<?> getAllSubjects() {
        try {
            log.info("Listando todos os assuntos");

            List<String> subjects = memoryRepository.findAllSubjects();

            log.info("Total de {} assuntos únicos encontrados", subjects.size());

            return ResponseEntity.ok(subjects);

        } catch (Exception e) {
            log.error("Erro ao listar assuntos: {}", e.getMessage(), e);
            return ResponseEntity.internalServerError()
                    .body(java.util.Map.of("error", e.getMessage()));
        }
    }

    /**
     * Endpoint de DEBUG para testar conversão sem importar
     */
    @PostMapping("/debug-import")
    public ResponseEntity<?> debugImport(@RequestBody String rawJson) {
        try {
            ImportRequest request = chatGPTImportService.convertToImportRequest(rawJson);

            Map<String, Object> debug = new HashMap<>();
            debug.put("totalConversations", request.conversations().size());

            List<Map<String, Object>> conversationsDebug = new ArrayList<>();
            for (int i = 0; i < request.conversations().size(); i++) {
                ImportRequest.ChatGPTConversation conv = request.conversations().get(i);
                Map<String, Object> convInfo = new HashMap<>();
                convInfo.put("index", i);
                convInfo.put("title", conv.title());
                convInfo.put("totalMessages", conv.messages() != null ? conv.messages().size() : 0);

                if (conv.messages() != null && !conv.messages().isEmpty()) {
                    List<Map<String, String>> messagesPreview = new ArrayList<>();
                    for (int j = 0; j < Math.min(3, conv.messages().size()); j++) {
                        var msg = conv.messages().get(j);
                        Map<String, String> msgInfo = new HashMap<>();
                        msgInfo.put("role", msg.role());
                        msgInfo.put("content", msg.content().substring(0, Math.min(50, msg.content().length())) + "...");
                        messagesPreview.add(msgInfo);
                    }
                    convInfo.put("messagesPreview", messagesPreview);
                }

                conversationsDebug.add(convInfo);
            }

            debug.put("conversations", conversationsDebug);

            return ResponseEntity.ok(debug);

        } catch (Exception e) {
            log.error("Erro em debug-import", e);
            return ResponseEntity.badRequest().body(Map.of(
                    "error", e.getMessage(),
                    "stackTrace", e.getStackTrace()[0].toString()
            ));
        }
    }

    @PostMapping("/import")
    public ResponseEntity<?> importConversations(@RequestBody String rawJson) {
        long startTime = System.currentTimeMillis();

        try {
            log.info("Recebendo requisição de importação (tamanho: {} bytes)", rawJson.length());

            // Validação: tamanho máximo (10 MB)
            if (rawJson.length() > 10 * 1024 * 1024) {
                return ResponseEntity.badRequest()
                        .body(java.util.Map.of("error", "Arquivo muito grande. Máximo: 10 MB"));
            }

            // Converte automaticamente (detecta formato ChatGPT ou simplificado)
            ImportRequest request;
            try {
                request = chatGPTImportService.convertToImportRequest(rawJson);
            } catch (Exception e) {
                log.error("Erro ao converter formato: {}", e.getMessage());
                return ResponseEntity.badRequest()
                        .body(java.util.Map.of(
                                "error", "Formato inválido: " + e.getMessage(),
                                "hint", "Envie o arquivo exportado do ChatGPT (conversations.json) ou formato {conversations:[...]}"
                        ));
            }

            // Validação: limite de conversas por request (evita timeout)
            if (request.conversations().size() > 100) {
                return ResponseEntity.badRequest()
                        .body(java.util.Map.of(
                                "error", "Muitas conversas de uma vez (limite: 100). Divida em lotes menores.",
                                "totalConversations", request.conversations().size()
                        ));
            }

        log.info("Iniciando importação de {} conversas", request.conversations().size());

        int memoriesImported = 0;
        int duplicatesSkipped = 0;
        int totalMessages = 0;
        List<String> subjectsCreated = new ArrayList<>();
        List<ImportResponse.ImportError> errors = new ArrayList<>();

        for (int i = 0; i < request.conversations().size(); i++) {
            try {
                ImportRequest.ChatGPTConversation conversation = request.conversations().get(i);
                
                log.info("Conversa {}: título='{}', {} mensagens", 
                        i, conversation.title(), 
                        conversation.messages() != null ? conversation.messages().size() : 0);
                
                String subject = conversation.title() != null && !conversation.title().isBlank()
                            ? conversation.title().toLowerCase().substring(0, Math.min(conversation.title().length(), 50))
                            : "importado do chatgpt";

                    // Agrupa pares de pergunta-resposta
                    for (int j = 0; j < conversation.messages().size() - 1; j++) {
                        ImportRequest.ChatGPTConversation.Message userMsg = conversation.messages().get(j);
                        ImportRequest.ChatGPTConversation.Message assistantMsg = conversation.messages().get(j + 1);

                        if ("user".equals(userMsg.role()) && "assistant".equals(assistantMsg.role())) {
                            totalMessages += 2;

                            // Validação: conteúdo não pode estar vazio
                            if (userMsg.content() == null || userMsg.content().isBlank() ||
                                assistantMsg.content() == null || assistantMsg.content().isBlank()) {
                                continue;
                            }

                            // Verifica duplicata (mesma pergunta + resposta)
                            List<Memory> existing = memoryRepository.findAll().stream()
                                    .filter(m -> m.getQuestion().equals(userMsg.content())
                                            && m.getAnswer().equals(assistantMsg.content()))
                                    .toList();

                            if (existing.isEmpty()) {
                                Memory memory = Memory.builder()
                                        .subject(subject)
                                        .question(userMsg.content())
                                        .answer(assistantMsg.content())
                                        .build();

                                saveMemoryUseCase.execute(memory);
                                memoriesImported++;

                                if (!subjectsCreated.contains(subject)) {
                                    subjectsCreated.add(subject);
                                }
                            } else {
                                duplicatesSkipped++;
                            }

                            j++; // Pula a resposta que já processamos
                        }
                    }
                } catch (Exception e) {
                    log.error("Erro ao processar conversa {}: {}", i, e.getMessage());
                    errors.add(new ImportResponse.ImportError(i, e.getMessage()));
                }
            }

            long duration = System.currentTimeMillis() - startTime;

            ImportResponse response = new ImportResponse(
                    request.conversations().size(),
                    totalMessages,
                    memoriesImported,
                    duplicatesSkipped,
                    duration,
                    subjectsCreated,
                    errors
            );

            log.info("Importação concluída: {} memórias importadas, {} duplicadas puladas, {} erros em {}ms",
                    memoriesImported, duplicatesSkipped, errors.size(), duration);

            return ResponseEntity.ok(response);

        } catch (Exception e) {
            log.error("Erro ao importar conversas: {}", e.getMessage(), e);
            return ResponseEntity.internalServerError()
                    .body(java.util.Map.of(
                            "error", "Erro interno ao processar importação: " + e.getMessage(),
                            "type", e.getClass().getSimpleName()
                    ));
        }
    }
}