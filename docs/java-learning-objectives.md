# Java learning objectives

The objectives below are written for a university Java course. Stage 01 practices the first group. The later groups are listed so the purpose of the empty packages is clear. They are not implemented.

## Practiced in Stage 01

After this stage, a student should be able to explain and modify the following.

1. **A Maven layout.** Production code is under `src/main/java`, resources are under `src/main/resources`, and tests are under `src/test/java`. `mvn test` and `mvn package` are different lifecycle goals.
2. **Packages as boundaries.** `com.balletflow.controller` is not a folder name only. It is the package declared at the top of the controller, and it matches the directory.
3. **The JavaFX lifecycle.** `main` calls `launch`. JavaFX then calls `start(Stage)` on the JavaFX application thread. Controls are created and updated on that thread.
4. **FXML and the controller.** `fx:controller` selects the class. `fx:id` selects the field. `initialize` runs after injection. The visible title is set in Java so the test can observe it.
5. **CSS kept apart from Java.** Changing a color does not require a change to `WelcomeController`.
6. **A JUnit 5 test.** `@Test` marks a test method. `@BeforeAll` starts the JavaFX toolkit once, because loading FXML needs it. The test fails if the welcome view does not show the text `BalletFlow`.
7. **Classpath resources.** The FXML and CSS files are loaded with `Class.getResource`, not with a path on one developer's computer.
8. **A Maven profile for a platform library.** JavaFX native jars use a classifier. The project selects `linux`, `linux-aarch64`, `win`, `mac`, or `mac-aarch64` from the operating system. The property is not hardcoded to Windows, because that would break a Linux build.

## Roadmap

The course continues through ten stages. Only Stage 01 is implemented, and it is approved. Stage 02 is ready to start after explicit approval and has not been started. Stages 03 through 10 stay locked until the previous stage is approved. The names below are the approved plan in `docs/project-plan.md`.

1. Project Foundation
2. Database Integration
3. Java Domain Model and OOP
4. Repository and Service Layer
5. JavaFX UI and Dashboard
6. School Administration
7. Attendance and Payments
8. Performances, Analytics and Reports
9. Testing, Security and Quality
10. GitHub Portfolio Release

## Not practiced yet

These objectives belong to later stages. The packages exist so the names are already familiar.

- Design small domain classes with clear fields and constructors (`model`).
- Validate input and report the result without using a JavaFX control (`validation`).
- Choose checked or unchecked exceptions and avoid catching `Exception` (`exception`).
- Open a JDBC `Connection`, use a `PreparedStatement`, and close both (`repository`).
- Keep SQL parameters out of the source repository (`config`).
- Put a use case in a service method that a controller can call (`service`).
- Remove duplication only when a second caller appears (`util`).

## How to study this stage

1. Run `mvn javafx:run` and confirm the window title and the heading.
2. Change the subtitle in `welcome-view.fxml`, run the application again, and see the smoke test fail for the old expected subtitle.
3. Restore the subtitle, then change only the title color in `app.css` and confirm that no Java file had to change.
