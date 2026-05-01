package com.robot.chat.gu.infrastructure.openai;

import com.robot.chat.gu.domain.AIClient;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.client.JdkClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;

import java.net.http.HttpClient;
import java.time.Duration;
import java.util.List;
import java.util.Map;

@Slf4j
@Component
@ConditionalOnProperty(name = "ai.provider", havingValue = "openai", matchIfMissing = true)
public class OpenAiClient implements AIClient {

    @Value("${openai.api.key}")
    private String apiKey;

    @Override
    public String ask(String prompt) {
        log.info("Chamando OpenAI API com modelo: gpt-4.1-mini");

        try {
            // HttpClient com timeout de 30 segundos
            HttpClient httpClient = HttpClient.newBuilder()
                    .connectTimeout(Duration.ofSeconds(30))
                    .build();

            JdkClientHttpRequestFactory requestFactory = new JdkClientHttpRequestFactory(httpClient);
            requestFactory.setReadTimeout(Duration.ofSeconds(30));

            RestClient client = RestClient.builder()
                    .requestFactory(requestFactory)
                    .build();

            Map<String, Object> requestBody = Map.of(
                    "model", "gpt-4.1-mini",
                    "messages", List.of(
                            Map.of("role", "user", "content", prompt)
                    )
            );

            long startTime = System.currentTimeMillis();

            @SuppressWarnings("unchecked")
            Map<String, Object> response = client.post()
                    .uri("https://api.openai.com/v1/chat/completions")
                    .header(HttpHeaders.AUTHORIZATION, "Bearer " + apiKey)
                    .contentType(MediaType.APPLICATION_JSON)
                    .body(requestBody)
                    .retrieve()
                    .body(Map.class);

            long duration = System.currentTimeMillis() - startTime;
            log.info("OpenAI API respondeu em {}ms", duration);

            if (response == null) {
                throw new RuntimeException("Resposta da OpenAI veio nula");
            }

            @SuppressWarnings("unchecked")
            List<Map<String, Object>> choices =
                    (List<Map<String, Object>>) response.get("choices");

            if (choices == null || choices.isEmpty()) {
                throw new RuntimeException("OpenAI não retornou choices. Resposta: " + response);
            }

            @SuppressWarnings("unchecked")
            Map<String, Object> message =
                    (Map<String, Object>) choices.get(0).get("message");

            if (message == null) {
                throw new RuntimeException("Campo 'message' ausente na resposta da OpenAI");
            }

            String answer = message.get("content").toString();
            log.info("Resposta recebida da OpenAI com {} caracteres", answer.length());

            return answer;

        } catch (RestClientException e) {
            log.error("Erro ao chamar OpenAI API: {}", e.getMessage(), e);
            throw new RuntimeException("Falha ao comunicar com OpenAI: " + e.getMessage(), e);
        } catch (Exception e) {
            log.error("Erro inesperado ao processar resposta da OpenAI: {}", e.getMessage(), e);
            throw new RuntimeException("Erro ao processar resposta da OpenAI: " + e.getMessage(), e);
        }
    }
}