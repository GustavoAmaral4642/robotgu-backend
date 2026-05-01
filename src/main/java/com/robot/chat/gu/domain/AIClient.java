package com.robot.chat.gu.domain;

/**
 * Porta para clientes de IA (OpenAI, Gemini, Claude, etc.)
 */
public interface AIClient {

    /**
     * Envia um prompt para a IA e retorna a resposta
     *
     * @param prompt o texto/pergunta a ser enviado
     * @return a resposta gerada pela IA
     */
    String ask(String prompt);
}

