package com.balletflow.config;

import com.balletflow.exception.DatabaseException;
import org.junit.jupiter.api.Test;

import java.sql.Connection;
import java.sql.SQLException;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.junit.jupiter.api.Assumptions.assumeTrue;

/**
 * Integration tests for a real MySQL connection.
 * <p>
 * Every test is skipped when MySQL cannot be reached with the current environment.
 * The Stage 01 smoke tests do not use this class.
 */
class DatabaseIntegrationTest {

    private static final String WRONG_PASSWORD = "wrong-password-for-balletflow";
    private static final String SKIP_MESSAGE =
            "SKIPPED: MySQL is not reachable. Set DB_USER and DB_PASSWORD, create the balletflow database, and run mvn test again.";

    @Test
    void connectionAndSelectOneSucceed() throws DatabaseException {
        DatabaseConfig config = requireDatabase();
        DatabaseHealth health = new DatabaseHealthCheck(new DatabaseConnection(config)).check();

        assertEquals(1, health.probeValue());
        assertFalse(health.serverVersion().isBlank());
    }

    @Test
    void selectedDatabaseMatchesTheConfiguration() throws DatabaseException {
        DatabaseConfig config = requireDatabase();
        DatabaseHealth health = new DatabaseHealthCheck(new DatabaseConnection(config)).check();

        assertEquals(config.databaseName(), health.databaseName());
    }

    @Test
    void expectedTablesArePresent() throws DatabaseException {
        DatabaseConfig config = requireDatabase();
        DatabaseHealth health = new DatabaseHealthCheck(new DatabaseConnection(config)).check();

        assertTrue(health.tableNames().containsAll(DatabaseHealthCheck.expectedTables()),
                "Missing tables. Run the scripts in database/schema in order. Found: " + health.tableNames());
    }

    @Test
    void incorrectPasswordIsRejected() {
        DatabaseConfig config = requireDatabase();
        DatabaseConfig rejected = config.withPassword(WRONG_PASSWORD);

        DatabaseException failure = assertThrows(DatabaseException.class,
                () -> new DatabaseConnection(rejected).open());

        assertFalse(failure.getMessage().contains(WRONG_PASSWORD));
        assertFalse(String.valueOf(failure.getCause()).contains(WRONG_PASSWORD));
    }

    @Test
    void connectionIsClosedAfterTheCheck() throws DatabaseException, SQLException {
        DatabaseConfig config = requireDatabase();
        DatabaseConnection databaseConnection = new DatabaseConnection(config);
        try (Connection connection = databaseConnection.open()) {
            assertFalse(connection.isClosed());
        }
        try (Connection connection = databaseConnection.open()) {
            connection.close();
            assertTrue(connection.isClosed());
        }
    }

    private static DatabaseConfig requireDatabase() {
        try {
            DatabaseConfig config = DatabaseConfig.fromEnvironment();
            try (Connection connection = new DatabaseConnection(config).open()) {
                assumeTrue(connection.isValid(2), SKIP_MESSAGE);
            }
            return config;
        } catch (IllegalArgumentException | DatabaseException | SQLException exception) {
            assumeTrue(false, SKIP_MESSAGE);
            throw new IllegalStateException(SKIP_MESSAGE);
        }
    }
}
