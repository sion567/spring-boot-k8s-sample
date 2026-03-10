package com.example.demo.exception;

import lombok.Getter;

public class NotFoundException extends RuntimeException {
    @Getter
    private final Long id;
    public NotFoundException(String message, Long id) {
        super(message);
        this.id = id;
    }
}