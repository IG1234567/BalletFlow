package com.balletflow.exception;

/**
 * A checked failure while opening or using the BalletFlow database.
 * <p>
 * The cause is kept so the caller can see the original JDBC error.
 * The message must not contain a password.
 */
public class DatabaseException extends Exception {

    /**
     * Creates a database failure that wraps the original error.
     *
     * @param message a description that does not include credentials
     * @param cause the JDBC or driver failure
     */
    public DatabaseException(String message, Throwable cause) {
        super(message, cause);
    }
}
