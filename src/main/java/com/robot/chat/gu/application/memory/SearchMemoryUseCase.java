package com.robot.chat.gu.application.memory;

import com.robot.chat.gu.domain.Memory;
import com.robot.chat.gu.domain.MemoryRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
public class SearchMemoryUseCase {

    private final MemoryRepository repository;

    /**
     * Busca memórias por subject, limitando a 5 mais recentes
     * @param subject assunto a buscar
     * @return no máximo 5 memórias mais recentes
     */
    public List<Memory> execute(String subject) {
        return repository.searchBySubject(subject).stream()
                .limit(5)
                .toList();
    }
}