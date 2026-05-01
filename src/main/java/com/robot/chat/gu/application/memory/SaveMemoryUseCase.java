package com.robot.chat.gu.application.memory;

import com.robot.chat.gu.domain.Memory;
import com.robot.chat.gu.domain.MemoryRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;

@Service
@RequiredArgsConstructor
public class SaveMemoryUseCase {

    private final MemoryRepository repository;

    public void execute(Memory memory) {
        if (memory.getCreatedAt() == null) {
            memory.setCreatedAt(LocalDateTime.now());
        }
        repository.save(memory);
    }
}