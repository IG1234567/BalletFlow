package com.balletflow.controller;

import javafx.fxml.FXML;
import javafx.scene.control.Label;

/**
 * Controller for the welcome screen.
 * <p>
 * JavaFX creates this object, injects the label declared in the FXML file,
 * and then calls {@link #initialize()}.
 */
public class WelcomeController {

    @FXML
    private Label titleLabel;

    /**
     * Fills the title after the FXML fields have been injected.
     */
    @FXML
    private void initialize() {
        titleLabel.setText("BalletFlow");
    }
}
