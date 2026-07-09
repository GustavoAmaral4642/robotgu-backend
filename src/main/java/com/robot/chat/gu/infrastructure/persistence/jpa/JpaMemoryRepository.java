package com.robot.chat.gu.infrastructure.persistence.jpa;

import com.robot.chat.gu.infrastructure.persistence.entity.MemoryEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface JpaMemoryRepository extends JpaRepository<MemoryEntity, Long> {

    @Query("SELECT m FROM MemoryEntity m WHERE LOWER(m.subject) LIKE LOWER(CONCAT('%', :subject, '%')) ORDER BY m.createdAt DESC")
    List<MemoryEntity> findBySubjectContainingIgnoreCase(@Param("subject") String subject);

    @Query("SELECT DISTINCT m.subject FROM MemoryEntity m ORDER BY m.subject")
    List<String> findDistinctSubjects();

    /**
     * Busca inteligente por palavras-chave na pergunta ou resposta
     * Retorna até 5 memórias que contêm QUALQUER uma das keywords, ordenadas por data DESC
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
        LIMIT 5
    """)
    List<MemoryEntity> searchByKeywords(
        @Param("subject") String subject,
        @Param("keyword1") String keyword1,
        @Param("keyword2") String keyword2,
        @Param("keyword3") String keyword3,
        @Param("keyword4") String keyword4,
        @Param("keyword5") String keyword5
    );

    /**
     * Busca memórias por IDs específicos (seleção manual de contexto)
     * Ordena por data para manter consistência
     */
    @Query("SELECT m FROM MemoryEntity m WHERE m.id IN :ids ORDER BY m.createdAt DESC")
    List<MemoryEntity> findByIdInOrderByCreatedAtDesc(@Param("ids") List<Long> ids);
}
