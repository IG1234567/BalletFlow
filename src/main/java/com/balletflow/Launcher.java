package com.balletflow;

/**
 * Classpath entry point for an IDE run configuration.
 * <p>
 * JavaFX refuses to start when the main class itself extends
 * {@link javafx.application.Application} and JavaFX is on the classpath.
 * This class does not extend {@code Application}, so an IDE can run it
 * when {@code mvn javafx:run} is not being used.
 */
public final class Launcher {

    private Launcher() {
    }

    public static void main(String[] args) {
        BalletFlowApplication.main(args);
    }
}
