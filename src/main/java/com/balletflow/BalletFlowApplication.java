package com.balletflow;

import javafx.application.Application;
import javafx.fxml.FXMLLoader;
import javafx.scene.Parent;
import javafx.scene.Scene;
import javafx.stage.Stage;

import java.io.IOException;
import java.net.URL;

/**
 * JavaFX entry point for BalletFlow.
 * <p>
 * {@link #start(Stage)} runs after the toolkit is ready. It loads the welcome
 * view and shows the window. Business features are not part of Stage 01.
 */
public class BalletFlowApplication extends Application {

    static final String WELCOME_VIEW = "/com/balletflow/view/welcome-view.fxml";

    /** Width and height of the first window, in pixels. */
    private static final double SCENE_WIDTH = 840;
    private static final double SCENE_HEIGHT = 520;

    @Override
    public void start(Stage stage) throws IOException {
        FXMLLoader loader = new FXMLLoader(welcomeViewUrl());
        Parent root = loader.load();

        stage.setTitle("BalletFlow");
        stage.setScene(new Scene(root, SCENE_WIDTH, SCENE_HEIGHT));
        stage.setMinWidth(640);
        stage.setMinHeight(400);
        stage.show();
    }

    /**
     * Locates the welcome view on the classpath.
     *
     * @return the FXML resource URL
     * @throws IllegalStateException if the file was not packaged
     */
    public static URL welcomeViewUrl() {
        URL url = BalletFlowApplication.class.getResource(WELCOME_VIEW);
        if (url == null) {
            throw new IllegalStateException("Welcome view is missing from the classpath: " + WELCOME_VIEW);
        }
        return url;
    }

    public static void main(String[] args) {
        launch(args);
    }
}
