package com.balletflow.config;

import org.junit.jupiter.api.Test;

import java.util.HashMap;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;

/**
 * Unit tests for database settings. These tests do not open a database connection.
 */
class DatabaseConfigTest {

    private static final String SECRET = "s3cret-value";

    @Test
    void validConfigurationKeepsTheSuppliedValues() {
        DatabaseConfig config = DatabaseConfig.from(environment("db.example", "3307", "balletflow", "ballet", SECRET));

        assertEquals("db.example", config.host());
        assertEquals(3307, config.port());
        assertEquals("balletflow", config.databaseName());
        assertEquals("ballet", config.username());
        assertEquals(SECRET, config.password());
    }

    @Test
    void missingHostAndPortUseTheDefaults() {
        Map<String, String> environment = new HashMap<>();
        environment.put(DatabaseConfig.DATABASE_VARIABLE, "balletflow");
        environment.put(DatabaseConfig.USER_VARIABLE, "ballet");
        environment.put(DatabaseConfig.PASSWORD_VARIABLE, SECRET);

        DatabaseConfig config = DatabaseConfig.from(environment);

        assertEquals(DatabaseConfig.DEFAULT_HOST, config.host());
        assertEquals(DatabaseConfig.DEFAULT_PORT, config.port());
        assertEquals("jdbc:mysql://localhost:3306/balletflow", config.jdbcUrl());
    }

    @Test
    void invalidPortIsRejected() {
        IllegalArgumentException failure = assertThrows(IllegalArgumentException.class,
                () -> DatabaseConfig.from(environment("localhost", "abc", "balletflow", "ballet", SECRET)));

        assertFalse(failure.getMessage().contains(SECRET));
        assertEquals(DatabaseConfig.PORT_VARIABLE + " must be an integer from 1 to 65535.", failure.getMessage());
    }

    @Test
    void missingUsernameIsRejected() {
        Map<String, String> environment = environment("localhost", "3306", "balletflow", "ballet", SECRET);
        environment.remove(DatabaseConfig.USER_VARIABLE);

        IllegalArgumentException failure = assertThrows(IllegalArgumentException.class,
                () -> DatabaseConfig.from(environment));

        assertEquals(DatabaseConfig.USER_VARIABLE + " is required and must not be empty.", failure.getMessage());
        assertFalse(failure.getMessage().contains(SECRET));
    }

    @Test
    void missingPasswordIsRejected() {
        Map<String, String> environment = environment("localhost", "3306", "balletflow", "ballet", SECRET);
        environment.remove(DatabaseConfig.PASSWORD_VARIABLE);

        IllegalArgumentException failure = assertThrows(IllegalArgumentException.class,
                () -> DatabaseConfig.from(environment));

        assertEquals(DatabaseConfig.PASSWORD_VARIABLE + " is required and must not be empty.", failure.getMessage());
    }

    @Test
    void emptyDatabaseNameIsRejected() {
        IllegalArgumentException failure = assertThrows(IllegalArgumentException.class,
                () -> DatabaseConfig.from(environment("localhost", "3306", "   ", "ballet", SECRET)));

        assertEquals(DatabaseConfig.DATABASE_VARIABLE + " must not be empty.", failure.getMessage());
        assertFalse(failure.getMessage().contains(SECRET));
    }

    @Test
    void jdbcUrlDoesNotContainThePassword() {
        DatabaseConfig config = DatabaseConfig.from(environment("localhost", "3306", "balletflow", "ballet", SECRET));

        assertEquals("jdbc:mysql://localhost:3306/balletflow", config.jdbcUrl());
        assertFalse(config.jdbcUrl().contains(SECRET));
        assertFalse(config.toString().contains(SECRET));
    }

    @Test
    void passwordIsNotCopiedIntoAnErrorMessage() {
        IllegalArgumentException failure = assertThrows(IllegalArgumentException.class,
                () -> DatabaseConfig.from(environment("localhost", "70000", "ballet-flow", "ballet", SECRET)));

        assertFalse(failure.getMessage().contains(SECRET));
        assertFalse(String.valueOf(failure.getCause()).contains(SECRET));
    }

    private static Map<String, String> environment(
            String host, String port, String database, String username, String password) {
        Map<String, String> environment = new HashMap<>();
        environment.put(DatabaseConfig.HOST_VARIABLE, host);
        environment.put(DatabaseConfig.PORT_VARIABLE, port);
        environment.put(DatabaseConfig.DATABASE_VARIABLE, database);
        environment.put(DatabaseConfig.USER_VARIABLE, username);
        environment.put(DatabaseConfig.PASSWORD_VARIABLE, password);
        return environment;
    }
}
