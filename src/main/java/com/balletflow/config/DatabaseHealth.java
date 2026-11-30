package com.balletflow.config;

import java.util.List;

/**
 * The result of a read-only database health check.
 */
public final class DatabaseHealth {

    private final int probeValue;
    private final String databaseName;
    private final String serverVersion;
    private final List<String> tableNames;

    /**
     * Stores the values read from MySQL.
     *
     * @param probeValue the value returned by {@code SELECT 1}
     * @param databaseName the database selected by the connection
     * @param serverVersion the MySQL version string
     * @param tableNames table names in the selected database
     */
    public DatabaseHealth(int probeValue, String databaseName, String serverVersion, List<String> tableNames) {
        this.probeValue = probeValue;
        this.databaseName = databaseName;
        this.serverVersion = serverVersion;
        this.tableNames = List.copyOf(tableNames);
    }

    public int probeValue() {
        return probeValue;
    }

    public String databaseName() {
        return databaseName;
    }

    public String serverVersion() {
        return serverVersion;
    }

    public List<String> tableNames() {
        return tableNames;
    }
}
