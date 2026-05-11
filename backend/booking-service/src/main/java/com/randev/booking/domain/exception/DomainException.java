package com.randev.booking.domain.exception;

/**
 * Base exception for all domain-level errors.
 * Carries an error code for client-friendly error mapping.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public abstract class DomainException extends RuntimeException {

    private final String errorCode;

    protected DomainException(String message, String errorCode) {
        super(message);
        this.errorCode = errorCode;
    }

    public String getErrorCode() {
        return errorCode;
    }
}
