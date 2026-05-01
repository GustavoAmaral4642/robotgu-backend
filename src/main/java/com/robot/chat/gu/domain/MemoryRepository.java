package com.robot.chat.gu.domain;

import java.util.List;

public interface MemoryRepository {

    void save(Memory memory);

    List<Memory> searchBySubject(String subject);

    List<Memory> findAll();

    List<String> findAllSubjects();

    /**
     * Busca inteligente por palavras-chave extraídas da pergunta
     */
    List<Memory> searchByKeywords(String subject, List<String> keywords);
}