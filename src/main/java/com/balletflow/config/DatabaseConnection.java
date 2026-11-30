package com.balletflow.config;

import com.balletflow.exception.DatabaseException;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

/**
 * Opens one JDBC connection from a {@link DatabaseConfig}.
 * <p>
 * The caller closes the connection, normally with try-with-resources.
 * This class does not keep a connection open and does not use a pool.
 */
public final class DatabaseConnection {

    /** How long DriverManager waits for a login, in seconds. */
    private static final int LOGIN_TIMEOUT_SECONDS = 5;

    /** How long the driver waits to open the socket, in milliseconds. */
    private static final String CONNECT_TIMEOUT_MILLIS = "5000";

    /** How long the driver waits for a query response, in milliseconds. */
    private static final String SOCKET_TIMEOUT_MILLIS = "10000";

    private final DatabaseConfig config;

    /**
     * Stores the settings used by {@link #open()}.
     *
     * @param config validated connection settings
     */
    public DatabaseConnection(DatabaseConfig config) {
        if (config == null) {
            throw new IllegalArgumentException("Database configuration must not be null.");
        }
        this.config = config;
    }

    /**
     * Opens a new connection. The password is passed to the driver and is not written into the error message.
     *
     * @return an open JDBC connection
     * @throws DatabaseException when MySQL cannot be reached or rejects the login
     */
    public Connection open() throws DatabaseException {
        DriverManager.setLoginTimeout(LOGIN_TIMEOUT_SECONDS);
        Properties properties = new Properties();
        properties.setProperty("user", config.username());
        properties.setProperty("password", config.password());
        properties.setProperty("connectTimeout", CONNECT_TIMEOUT_MILLIS);
        properties.setProperty("socketTimeout", SOCKET_TIMEOUT_MILLIS);
        try {
            return DriverManager.getConnection(config.jdbcUrl(), properties);
        } catch (SQLException exception) {
            throw new DatabaseException(
                    "Could not connect to MySQL at "
                            + config.host() + ":" + config.port() + "/" + config.databaseName() + ".",
                    exception);
        }
    }

    public DatabaseConfig config() {
        return config;
    }
}
