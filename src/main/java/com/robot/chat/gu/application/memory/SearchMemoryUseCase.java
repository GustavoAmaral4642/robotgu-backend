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

    public List<Memory> execute(String subject) {
        return repository.searchBySubject(subject);
    }
}