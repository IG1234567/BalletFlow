# Stage 01 report — project foundation

## Goal

Create a Maven JavaFX application that compiles, passes a smoke test, and opens a welcome window titled BalletFlow. Do not add school records, SQL, or a framework.

## Environment inspected before the change

The repository on `main` contained only `README.md` with the heading `# BalletFlow`. There were no SQL files and no existing source to preserve.

Commands used to inspect the toolchain, and their results, are recorded in the validation section below. Maven was not installed on the development machine used for this stage. It was installed with the system package manager so the documented `mvn` commands could be run. The project itself does not vendor Maven.

## Files created

- `pom.xml` — Java 21, JavaFX 21.0.13, JUnit 5.14.5, JavaFX Maven plugin
- `.gitignore` — build output, IDE files, and local secret files
- `README.md`
- `docs/architecture.md`
- `docs/project-plan.md`
- `docs/java-learning-objectives.md`
- `docs/stage-reports/stage-01.md`
- `src/main/java/com/balletflow/BalletFlowApplication.java`
- `src/main/java/com/balletflow/Launcher.java`
- `src/main/java/com/balletflow/controller/WelcomeController.java`
- `package-info.java` in `config`, `model`, `repository`, `service`, `controller`, `util`, `exception`, and `validation`
- `src/main/resources/com/balletflow/view/welcome-view.fxml`
- `src/main/resources/com/balletflow/css/app.css`
- `src/test/java/com/balletflow/BalletFlowApplicationSmokeTest.java`

No existing SQL file was modified. None was present.

## Architecture decisions

- One base package, `com.balletflow`, with a package per layer.
- The welcome view is FXML plus CSS plus a controller. The controller sets the heading so the smoke test checks JavaFX behavior, not only a file on disk.
- No `module-info.java`. JavaFX is supplied on the module path by `mvn javafx:run`.
- `Launcher` is a separate main class for an IDE classpath run.
- The MySQL driver is not a dependency yet. Adding it before a repository exists would suggest that the database stage had started.
- JUnit Jupiter is test-scoped. Surefire 3.5.6 runs JUnit 5 without a vintage engine.

## Validation

These commands were run on the Stage 01 branch. Times below are Europe/Kyiv (UTC+2).

`java -version`

```text
openjdk version "21.0.13.0.3" 2026-10-24
OpenJDK Runtime Environment (build 21.0.13.0.3+1-1-24.04.1-Ubuntu)
OpenJDK 64-Bit Server VM (build 21.0.13.0.3+1-1-24.04.1-Ubuntu, mixed mode, sharing)
```

`mvn -version`

```text
Apache Maven 3.8.7
Maven home: /usr/share/maven
Java version: 21.0.13.0.3, vendor: Ubuntu, runtime: /usr/lib/jvm/java-21-openjdk-amd64
Default locale: en_US, platform encoding: UTF-8
OS name: "linux", version: "6.12.113+", arch: "amd64", family: "unix"
```

`mvn clean test` finished at 21:24 with `BUILD SUCCESS` in 1.664 seconds.

```text
Tests run: 2, Failures: 0, Errors: 0, Skipped: 0
```

During that run JavaFX printed:

```text
WARNING: Unsupported JavaFX configuration: classes were loaded from 'unnamed module @42607a4f'
```

The warning is explained under Known issues. It did not fail the test.

`mvn clean package` finished at 21:24 with `BUILD SUCCESS` in 1.719 seconds. It ran the same two tests again, with the same counts, and wrote `target/balletflow-0.1.0-SNAPSHOT.jar`.

`mvn javafx:run` opened a window on this machine. The window title was `BalletFlow`, the heading was `BalletFlow`, and the line under it was `Ballet School Management System`. The window client area was 840 by 520 pixels.

## Known issues

- `mvn test` prints `Unsupported JavaFX configuration: classes were loaded from 'unnamed module ...'`. Surefire loads JavaFX from the classpath. The tests still pass. `mvn javafx:run` puts JavaFX on the module path.
- `java -jar` on the packaged jar does not start JavaFX. Use `mvn javafx:run`.
- The smoke test needs a working JavaFX native toolkit. A machine without the graphical libraries JavaFX uses will fail that test even when the FXML file is valid.
- GitHub Actions is part of the planned stack and is not added in Stage 01.

## Manual verification

1. Install JDK 21 and Maven 3.8 or newer.
2. In the repository root, run `mvn clean test` and confirm the build ends with `BUILD SUCCESS`.
3. Run `mvn javafx:run`.
4. Confirm that the window title is `BalletFlow` and that the heading on the page is `BalletFlow`.
5. Confirm the line under the heading reads `Ballet School Management System`.
6. Close the window.

## Stop

Stage 01 ends here. Stage 02 needs explicit approval.
