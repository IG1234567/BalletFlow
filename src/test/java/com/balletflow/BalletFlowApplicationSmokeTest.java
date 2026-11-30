package com.balletflow;

import javafx.application.Platform;
import javafx.fxml.FXMLLoader;
import javafx.scene.Parent;
import javafx.scene.control.Labeled;
import javafx.scene.Node;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;

import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicReference;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

/**
 * Checks that the Stage 01 application can be loaded and that it shows BalletFlow.
 */
class BalletFlowApplicationSmokeTest {

    private static final String[] FOUNDATION_PACKAGES = {
            "com.balletflow.config",
            "com.balletflow.model",
            "com.balletflow.repository",
            "com.balletflow.service",
            "com.balletflow.controller",
            "com.balletflow.util",
            "com.balletflow.exception",
            "com.balletflow.validation"
    };

    @BeforeAll
    static void startJavaFxToolkit() throws InterruptedException {
        CountDownLatch started = new CountDownLatch(1);
        Platform.startup(started::countDown);
        assertTrue(started.await(15, TimeUnit.SECONDS), "JavaFX toolkit did not start");
    }

    @AfterAll
    static void stopJavaFxToolkit() {
        Platform.exit();
    }

    @Test
    void foundationPackagesAndWelcomeResourcesArePresent() throws ClassNotFoundException {
        for (String packageName : FOUNDATION_PACKAGES) {
            assertNotNull(Class.forName(packageName + ".package-info"), packageName);
        }
        assertNotNull(getClass().getResource("/com/balletflow/view/welcome-view.fxml"));
        assertNotNull(getClass().getResource("/com/balletflow/css/app.css"));
    }

    @Test
    void welcomeScreenDisplaysBalletFlow() throws Exception {
        AtomicReference<String> title = new AtomicReference<>();
        AtomicReference<String> subtitle = new AtomicReference<>();
        AtomicReference<String> stylesheet = new AtomicReference<>();
        AtomicReference<Throwable> failure = new AtomicReference<>();
        CountDownLatch loaded = new CountDownLatch(1);

        Platform.runLater(() -> {
            try {
                FXMLLoader loader = new FXMLLoader(BalletFlowApplication.welcomeViewUrl());
                Parent root = loader.load();
                title.set(textWithStyle(root, "title"));
                subtitle.set(textWithStyle(root, "subtitle"));
                if (root.getStylesheets().size() == 1) {
                    stylesheet.set(root.getStylesheets().get(0));
                }
            } catch (Throwable throwable) {
                failure.set(throwable);
            } finally {
                loaded.countDown();
            }
        });

        assertTrue(loaded.await(15, TimeUnit.SECONDS), "Welcome view was not loaded in time");
        if (failure.get() != null) {
            throw new AssertionError("Could not load the welcome view", failure.get());
        }
        assertEquals("BalletFlow", title.get());
        assertEquals("Ballet School Management System", subtitle.get());
        assertNotNull(stylesheet.get(), "Welcome view should attach app.css");
        assertTrue(stylesheet.get().contains("app.css"));
    }

    private static String textWithStyle(Parent root, String styleClass) {
        for (Node node : root.lookupAll("." + styleClass)) {
            if (node instanceof Labeled labeled) {
                return labeled.getText();
            }
        }
        return null;
    }
}
