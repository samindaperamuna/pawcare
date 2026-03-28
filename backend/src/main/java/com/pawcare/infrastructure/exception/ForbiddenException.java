package com.pawcare.infrastructure.exception;
public class ForbiddenException extends RuntimeException {
    public ForbiddenException(String msg) { super(msg); }
}
