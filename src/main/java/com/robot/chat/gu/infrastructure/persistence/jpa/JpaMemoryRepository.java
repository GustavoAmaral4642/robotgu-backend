package com.robot.chat.gu.infrastructure.persistence.jpa;

import com.robot.chat.gu.infrastructure.persistence.entity.MemoryEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface JpaMemoryRepository extends JpaRepository<MemoryEntity, Long> {

    List<MemoryEntity> findBySubjectContainingIgnoreCase(String subject);

    @Query("SELECT DISTINCT m.subject FROM MemoryEntity m ORDER BY m.subject")
    List<String> findDistinctSubjects();

    /**
     * Busca inteligente por palavras-chave na pergunta ou resposta
     * Retorna memórias que contêm QUALQUER uma das keywords
     */
    @Query("""
        SELECT m FROM MemoryEntity m 
        WHERE m.subject = :subject 
          AND (
            LOWER(m.question) LIKE LOWER(CONCAT('%', :keyword1, '%')) OR 
            LOWER(m.answer) LIKE LOWER(CONCAT('%', :keyword1, '%')) OR
            LOWER(m.question) LIKE LOWER(CONCAT('%', :keyword2, '%')) OR 
            LOWER(m.answer) LIKE LOWER(CONCAT('%', :keyword2, '%')) OR
            LOWER(m.question) LIKE LOWER(CONCAT('%', :keyword3, '%')) OR 
            LOWER(m.answer) LIKE LOWER(CONCAT('%', :keyword3, '%')) OR
            LOWER(m.question) LIKE LOWER(CONCAT('%', :keyword4, '%')) OR 
            LOWER(m.answer) LIKE LOWER(CONCAT('%', :keyword4, '%')) OR
            LOWER(m.question) LIKE LOWER(CONCAT('%', :keyword5, '%')) OR 
            LOWER(m.answer) LIKE LOWER(CONCAT('%', :keyword5, '%'))
          )
        ORDER BY m.createdAt DESC
    """)
    List<MemoryEntity> searchByKeywords(
        @Param("subject") String subject,
        @Param("keyword1") String keyword1,
        @Param("keyword2") String keyword2,
        @Param("keyword3") String keyword3,
        @Param("keyword4") String keyword4,
        @Param("keyword5") String keyword5
    );
}
