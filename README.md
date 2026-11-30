# BalletFlow

BalletFlow is a desktop application for managing a ballet school. This repository is a university Java and database project, written so that each stage stays readable and can also stand as a portfolio project.

**Current delivery: Stage 01, project foundation.** The application opens a welcome window. It does not store data yet.

## Technology

| Area | Choice |
| --- | --- |
| Language | Java 21 LTS |
| User interface | JavaFX, FXML, and CSS |
| Build | Maven |
| Database (later stages) | MySQL 8 through JDBC |
| Tests | JUnit 5 |
| Version control | Git |

Stage 01 does not use Spring Boot or Hibernate. Database access, when it is added in Stage 02, will be written with JDBC so the SQL and the Java remain visible. The approved work is the ten-stage roadmap in [docs/project-plan.md](docs/project-plan.md).

## Prerequisites

- JDK 21
- Maven 3.8 or newer
- A desktop session, when you want to see the window

MySQL is not required for Stage 01.

Check the installed tools:

```bash
java -version
mvn -version
```

## Build, test, and launch

From the repository root:

```bash
mvn clean test
mvn clean package
mvn javafx:run
```

`mvn clean test` compiles the application and runs the JUnit 5 smoke test.

`mvn clean package` compiles the application, runs the tests, and writes the jar to `target/`.

`mvn javafx:run` opens the welcome window. Close the window to stop the process.

`mvn test` prints a JavaFX warning that classes were loaded from the unnamed module. Surefire puts JavaFX on the classpath. That warning does not fail the build. `mvn javafx:run` places JavaFX on the module path instead, which is the supported way to launch the window.

The packaged jar is not a complete JavaFX launch by itself. JavaFX must be placed on the module path, which `mvn javafx:run` does. If an IDE reports that the JavaFX runtime components are missing, run the main method of `com.balletflow.Launcher` instead of `BalletFlowApplication`.

Confirm which native JavaFX jars Maven selected:

```bash
mvn dependency:tree -Dincludes=org.openjfx
```

On Linux x64 the classifier is `linux`. On Windows x64 and on Windows ARM64 it is `win`. JavaFX 21.0.13 does not publish a Windows ARM64 classifier.

### Windows on ARM64

Windows on ARM64 can run a Java 21 x64 JDK through x64 emulation. That is the runtime this project supports. The `win` JavaFX jars contain x64 native libraries. An ARM64 JVM fails when it tries to load them, even after the jars have been downloaded.

Use one Java 21 x64 JDK for three things:

- `JAVA_HOME`, so Maven resolves and launches JavaFX
- the `java` and `javac` commands on your PATH
- the VS Code Java runtime, so the language server imports the project with `os.arch=amd64`

VS Code does not automatically use the shell `JAVA_HOME`. In your user settings, not in this repository, set `java.configuration.runtimes` to that x64 JDK and mark it as the default JavaSE-21 runtime. Set `java.jdt.ls.java.home` to a JDK 21 that this VS Code Java extension can run. Do not commit those absolute paths.

An ARM64 JDK may still appear first on PATH. For the current PowerShell window:

```powershell
$env:Path = "$env:JAVA_HOME\bin;$env:Path"
java -version
javac -version
mvn -version
```

For the current Git Bash window:

```bash
export PATH="$(cygpath -u "$JAVA_HOME")/bin:$PATH"
java -version
javac -version
mvn -version
```

`mvn -version` must report `arch: amd64` before you treat the Windows setup as ready. Then run the three Maven commands above. After pulling this fix, use **Java: Clean Java Language Server Workspace** once so VS Code drops the old unresolved `${javafx.platform}` classpath.

### Original SQL files

`database/original/my_project.sql` and `database/original/queries.sql` are the original university assignment. Stage 01 does not modify or execute them.

## Project layout

```text
src/main/java/com/balletflow
    BalletFlowApplication.java    JavaFX entry point
    Launcher.java                 IDE entry point
    config/                       settings, empty in Stage 01
    model/                        domain classes, empty in Stage 01
    repository/                   JDBC access, empty in Stage 01
    service/                      use cases, empty in Stage 01
    controller/                   JavaFX controllers
    util/                         shared helpers, empty in Stage 01
    exception/                    application exceptions, empty in Stage 01
    validation/                   input rules, empty in Stage 01
src/main/resources/com/balletflow
    view/welcome-view.fxml
    css/app.css
src/test/java/com/balletflow
    BalletFlowApplicationSmokeTest.java
```

Empty packages contain `package-info.java` so the intended responsibility of each package is documented and the directory is part of the source tree.

## Documentation

- [Architecture](docs/architecture.md)
- [Project plan](docs/project-plan.md)
- [Java learning objectives](docs/java-learning-objectives.md)
- [Stage 01 report](docs/stage-reports/stage-01.md)
- [Contributor rules](AGENTS.md)

## What this stage intentionally leaves out

There is no database schema, no user login, and no school data entry. Those belong to later stages and need an explicit decision before they are added.
