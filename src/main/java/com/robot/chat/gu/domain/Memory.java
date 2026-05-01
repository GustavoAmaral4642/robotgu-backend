package com.robot.chat.gu.domain;

import lombok.*;

import java.time.LocalDateTime;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Memory {

    private Long id;
    private String subject;
    private String question;
    private String answer;

    private LocalDateTime createdAt;
}