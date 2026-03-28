package com.pawcare.infrastructure.exception;
public class NotFoundException extends RuntimeException {
    public NotFoundException(String msg) { super(msg); }
}
