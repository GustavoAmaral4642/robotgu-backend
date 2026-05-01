package com.robot.chat.gu.infrastructure.gemini;

import com.robot.chat.gu.domain.AIClient;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.http.MediaType;
import org.springframework.http.client.JdkClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;

import java.net.http.HttpClient;
import java.time.Duration;
import java.util.List;
import java.util.Map;

/**
 * Cliente para Google Gemini API (FREE)
 * Docs: https://ai.google.dev/api/rest
 */
@Slf4j
@Component
@ConditionalOnProperty(name = "ai.provider", havingValue = "gemini")
public class GeminiClient implements AIClient {

    @Value("${gemini.api.key}")
    private String apiKey;

    @Value("${gemini.model:gemini-2.5-flash}")
    private String model;

    @Override
    public String ask(String prompt) {
        log.info("Chamando Gemini API com modelo: {}", model);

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

            String url = "https://generativelanguage.googleapis.com/v1beta/models/"
                         + model + ":generateContent?key=" + apiKey;

            log.info("URL Gemini: {}", url.replace(apiKey, "***"));

            Map<String, Object> requestBody = Map.of(
                    "contents", List.of(
                            Map.of("parts", List.of(
                                    Map.of("text", prompt)
                            ))
                    )
            );

            long startTime = System.currentTimeMillis();

            @SuppressWarnings("unchecked")
            Map<String, Object> response = client.post()
                    .uri(url)
                    .contentType(MediaType.APPLICATION_JSON)
                    .body(requestBody)
                    .retrieve()
                    .body(Map.class);

            long duration = System.currentTimeMillis() - startTime;
            log.info("Gemini API respondeu em {}ms", duration);

            if (response == null) {
                throw new RuntimeException("Resposta do Gemini veio nula");
            }

            @SuppressWarnings("unchecked")
            List<Map<String, Object>> candidates =
                    (List<Map<String, Object>>) response.get("candidates");

            if (candidates == null || candidates.isEmpty()) {
                throw new RuntimeException("Gemini não retornou candidates. Resposta: " + response);
            }

            @SuppressWarnings("unchecked")
            Map<String, Object> content =
                    (Map<String, Object>) candidates.get(0).get("content");

            if (content == null) {
                throw new RuntimeException("Campo 'content' ausente na resposta do Gemini");
            }

            @SuppressWarnings("unchecked")
            List<Map<String, Object>> parts =
                    (List<Map<String, Object>>) content.get("parts");

            if (parts == null || parts.isEmpty()) {
                throw new RuntimeException("Campo 'parts' ausente ou vazio na resposta do Gemini");
            }

            String answer = parts.get(0).get("text").toString();
            log.info("Resposta recebida do Gemini com {} caracteres", answer.length());

            return answer;

        } catch (RestClientException e) {
            log.error("Erro ao chamar Gemini API: {}", e.getMessage(), e);
            log.error("Classe do erro: {}", e.getClass().getName());
            if (e.getCause() != null) {
                log.error("Causa raiz: {}", e.getCause().getMessage());
            }
            throw new RuntimeException("Falha ao comunicar com Gemini: " + e.getMessage(), e);
        } catch (Exception e) {
            log.error("Erro inesperado ao processar resposta do Gemini: {}", e.getMessage(), e);
            throw new RuntimeException("Erro ao processar resposta do Gemini: " + e.getMessage(), e);
        }
    }
}

