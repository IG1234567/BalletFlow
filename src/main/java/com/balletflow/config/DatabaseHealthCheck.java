package com.balletflow.config;

import com.balletflow.exception.DatabaseException;

import java.sql.Connection;
import java.sql.DatabaseMetaData;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

/**
 * Checks that MySQL accepts a connection and can answer a read-only query.
 * <p>
 * The check does not insert, update, or delete school records.
 * Run it from the command line with {@link #main(String[])}.
 */
public final class DatabaseHealthCheck {

    private static final List<String> EXPECTED_TABLES = List.of(
            "attendance",
            "ballet_level",
            "ballet_scene",
            "class",
            "class_type",
            "payment",
            "payment_status",
            "payment_type",
            "preparation",
            "preparation_status",
            "student",
            "student_status",
            "studio",
            "target_type",
            "teacher"
    );

    private final DatabaseConnection databaseConnection;

    /**
     * Uses the given connection factory for one check.
     *
     * @param databaseConnection settings and JDBC opener
     */
    public DatabaseHealthCheck(DatabaseConnection databaseConnection) {
        if (databaseConnection == null) {
            throw new IllegalArgumentException("Database connection must not be null.");
        }
        this.databaseConnection = databaseConnection;
    }

    /**
     * Reads the environment and prints the health result.
     * A missing setting or a refused connection prints the error and exits with status 1.
     * The password is not printed.
     *
     * @param args ignored
     */
    public static void main(String[] args) {
        try {
            DatabaseConfig config = DatabaseConfig.fromEnvironment();
            DatabaseHealth health = new DatabaseHealthCheck(new DatabaseConnection(config)).check();
            System.out.println("Database: " + health.databaseName());
            System.out.println("Server: " + health.serverVersion());
            System.out.println("SELECT 1: " + health.probeValue());
            System.out.println("Tables: " + health.tableNames());
        } catch (IllegalArgumentException | DatabaseException exception) {
            System.err.println(exception.getMessage());
            System.exit(1);
        }
    }

    /**
     * Opens a connection, runs the read-only checks, and closes the connection.
     *
     * @return the values read from MySQL
     * @throws DatabaseException when the connection or a query fails
     */
    public DatabaseHealth check() throws DatabaseException {
        try (Connection connection = databaseConnection.open()) {
            connection.setReadOnly(true);
            int probe = readInt(connection, "SELECT 1");
            String databaseName = readString(connection, "SELECT DATABASE()");
            String version = readString(connection, "SELECT VERSION()");
            List<String> tables = readTableNames(connection);
            return new DatabaseHealth(probe, databaseName, version, tables);
        } catch (SQLException exception) {
            throw new DatabaseException("The database health check could not read from MySQL.", exception);
        }
    }

    /**
     * The 15 tables described by the original ballet-school assignment.
     *
     * @return table names in alphabetical order
     */
    public static List<String> expectedTables() {
        return EXPECTED_TABLES;
    }

    private static int readInt(Connection connection, String sql) throws SQLException {
        try (Statement statement = connection.createStatement();
             ResultSet results = statement.executeQuery(sql)) {
            if (!results.next()) {
                throw new SQLException(sql + " returned no row.");
            }
            return results.getInt(1);
        }
    }

    private static String readString(Connection connection, String sql) throws SQLException {
        try (Statement statement = connection.createStatement();
             ResultSet results = statement.executeQuery(sql)) {
            if (!results.next()) {
                throw new SQLException(sql + " returned no row.");
            }
            return results.getString(1);
        }
    }

    private static List<String> readTableNames(Connection connection) throws SQLException {
        DatabaseMetaData metadata = connection.getMetaData();
        List<String> names = new ArrayList<>();
        try (ResultSet tables = metadata.getTables(connection.getCatalog(), null, "%", new String[]{"TABLE"})) {
            while (tables.next()) {
                names.add(tables.getString("TABLE_NAME"));
            }
        }
        Collections.sort(names);
        return names;
    }
}
