package com.balletflow.config;

import java.util.Map;
import java.util.regex.Pattern;

/**
 * Connection settings for the BalletFlow MySQL database.
 * <p>
 * The host, port, and database name have non-secret defaults.
 * The username and password always come from the caller.
 * {@link #toString()} does not include the password.
 */
public final class DatabaseConfig {

    /** Environment variable for the MySQL host. */
    public static final String HOST_VARIABLE = "DB_HOST";

    /** Environment variable for the MySQL port. */
    public static final String PORT_VARIABLE = "DB_PORT";

    /** Environment variable for the database name. */
    public static final String DATABASE_VARIABLE = "DB_NAME";

    /** Environment variable for the MySQL user. */
    public static final String USER_VARIABLE = "DB_USER";

    /** Environment variable for the MySQL password. */
    public static final String PASSWORD_VARIABLE = "DB_PASSWORD";

    /** Used when {@code DB_HOST} is not set. */
    public static final String DEFAULT_HOST = "localhost";

    /** Used when {@code DB_PORT} is not set. */
    public static final int DEFAULT_PORT = 3306;

    /** Used when {@code DB_NAME} is not set. */
    public static final String DEFAULT_DATABASE = "balletflow";

    private static final int MINIMUM_PORT = 1;
    private static final int MAXIMUM_PORT = 65535;
    private static final Pattern DATABASE_NAME = Pattern.compile("[A-Za-z0-9_]{1,64}");

    private final String host;
    private final int port;
    private final String databaseName;
    private final String username;
    private final String password;

    private DatabaseConfig(String host, int port, String databaseName, String username, String password) {
        this.host = host;
        this.port = port;
        this.databaseName = databaseName;
        this.username = username;
        this.password = password;
    }

    /**
     * Reads the process environment.
     *
     * @return a validated configuration
     * @throws IllegalArgumentException when a required value is missing or invalid
     */
    public static DatabaseConfig fromEnvironment() {
        return from(System.getenv());
    }

    /**
     * Builds a configuration from an explicit map. Tests use this method.
     *
     * @param environment names and values, usually from the environment
     * @return a validated configuration
     * @throws IllegalArgumentException when a required value is missing or invalid
     */
    public static DatabaseConfig from(Map<String, String> environment) {
        if (environment == null) {
            throw new IllegalArgumentException("Database environment must not be null.");
        }
        String host = textOrDefault(environment, HOST_VARIABLE, DEFAULT_HOST);
        int port = parsePort(textOrDefault(environment, PORT_VARIABLE, Integer.toString(DEFAULT_PORT)));
        String databaseName = textOrDefault(environment, DATABASE_VARIABLE, DEFAULT_DATABASE);
        String username = required(environment, USER_VARIABLE);
        String password = required(environment, PASSWORD_VARIABLE);
        validateHost(host);
        validateDatabaseName(databaseName);
        return new DatabaseConfig(host, port, databaseName, username, password);
    }

    /**
     * Returns a copy that uses a different password.
     * The health check uses this to prove that a wrong password is rejected.
     *
     * @param replacement a non-empty password
     * @return a new configuration
     * @throws IllegalArgumentException when the replacement is missing
     */
    public DatabaseConfig withPassword(String replacement) {
        if (replacement == null || replacement.isBlank()) {
            throw new IllegalArgumentException(PASSWORD_VARIABLE + " is required and must not be empty.");
        }
        return new DatabaseConfig(host, port, databaseName, username, replacement);
    }

    /**
     * Builds the JDBC URL. The password is not part of the URL.
     *
     * @return a URL such as {@code jdbc:mysql://localhost:3306/balletflow}
     */
    public String jdbcUrl() {
        return "jdbc:mysql://" + host + ":" + port + "/" + databaseName;
    }

    public String host() {
        return host;
    }

    public int port() {
        return port;
    }

    public String databaseName() {
        return databaseName;
    }

    public String username() {
        return username;
    }

    public String password() {
        return password;
    }

    @Override
    public String toString() {
        return "DatabaseConfig[host=" + host
                + ", port=" + port
                + ", database=" + databaseName
                + ", username=" + username
                + "]";
    }

    private static String textOrDefault(Map<String, String> environment, String name, String fallback) {
        if (!environment.containsKey(name) || environment.get(name) == null) {
            return fallback;
        }
        String value = environment.get(name).trim();
        if (value.isEmpty()) {
            throw new IllegalArgumentException(name + " must not be empty.");
        }
        return value;
    }

    private static String required(Map<String, String> environment, String name) {
        String value = environment.get(name);
        if (value == null || value.isBlank()) {
            throw new IllegalArgumentException(name + " is required and must not be empty.");
        }
        return value;
    }

    private static int parsePort(String value) {
        try {
            int port = Integer.parseInt(value);
            if (port < MINIMUM_PORT || port > MAXIMUM_PORT) {
                throw new IllegalArgumentException(
                        PORT_VARIABLE + " must be an integer from 1 to 65535.");
            }
            return port;
        } catch (NumberFormatException exception) {
            throw new IllegalArgumentException(
                    PORT_VARIABLE + " must be an integer from 1 to 65535.", exception);
        }
    }

    private static void validateHost(String host) {
        if (host.isBlank()) {
            throw new IllegalArgumentException(HOST_VARIABLE + " must not be empty.");
        }
    }

    private static void validateDatabaseName(String databaseName) {
        if (!DATABASE_NAME.matcher(databaseName).matches()) {
            throw new IllegalArgumentException(
                    DATABASE_VARIABLE + " must contain 1 to 64 letters, digits, or underscores.");
        }
    }
}
