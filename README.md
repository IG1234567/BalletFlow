# BalletFlow

BalletFlow is a desktop application for managing a ballet school. This repository is a university Java and database project, written so that each stage stays readable and can also stand as a portfolio project.

**Stage 01 — Approved.** The application opens a welcome window. It does not store data yet.

**Stage 02 — Implemented, not approved.** The project can open a MySQL connection. It still does not edit school records from the window. Approval waits for local MySQL validation.

## Technology

| Area | Choice |
| --- | --- |
| Language | Java 21 LTS |
| User interface | JavaFX, FXML, and CSS |
| Build | Maven |
| Database | MySQL 8 through JDBC |
| Tests | JUnit 5 |
| Version control | Git |

The project does not use Spring Boot or Hibernate. Stage 02 database access is written with JDBC so the SQL and the Java remain visible. The approved work is the ten-stage roadmap in [docs/project-plan.md](docs/project-plan.md). Stage 01 is approved. Stage 02 is not approved yet.

## Prerequisites

- JDK 21
- Maven 3.8 or newer
- A desktop session, when you want to see the window

MySQL 8 is required only for the database health check and the integration tests. The Stage 01 welcome screen and its smoke test do not open a connection.

## Database

The application database is named `balletflow`. Create it with the scripts in [database/README.md](database/README.md). The original files in `database/original/` stay unchanged and are not the script that creates `balletflow`.

Set these variables in the shell. Do not commit the password.

```bash
export DB_HOST=localhost
export DB_PORT=3306
export DB_NAME=balletflow
export DB_USER=your_mysql_user
export DB_PASSWORD=your_mysql_password
```

`DB_HOST`, `DB_PORT`, and `DB_NAME` may be omitted. They default to `localhost`, `3306`, and `balletflow`. `DB_USER` and `DB_PASSWORD` are required.

Check the connection:

```bash
mvn -q org.codehaus.mojo:exec-maven-plugin:3.5.0:java -Dexec.mainClass=com.balletflow.config.DatabaseHealthCheck
```

The command prints the selected database, the server version, and the table names. It does not print the password. A missing setting or a refused login prints one error line and exits with status 1.

The design of the 15 tables is in [docs/database-design.md](docs/database-design.md).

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

`mvn clean test` compiles the application and runs the JUnit 5 tests. The Stage 01 smoke tests and the database configuration tests run without MySQL. The database integration tests are skipped when MySQL cannot be reached. The summary lists skipped tests separately from passed tests.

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

The compatible setup is a Java 21 x64 JDK, JavaFX 21.0.13 with the `win` classifier, and Maven running on that same x64 JDK. Windows on ARM64 runs that JDK through x64 emulation. This setup was confirmed on Windows 11 ARM64: Maven resolved classifier `win`, the tests and package succeeded, the welcome window opened, and VS Code reported 0 errors and 0 warnings. Those Windows results are recorded in the Stage 01 report. The `win` jars contain x64 native libraries. An ARM64 JVM fails when it tries to load them, even after the jars have been downloaded.

Use one Java 21 x64 JDK for Maven and for the VS Code project runtime. Do not commit the absolute path of that JDK.

An ARM64 JDK may still appear first on PATH. The Git Bash command below affects only the current terminal session. A new terminal does not keep it, and it does not change the Windows system PATH.

```bash
export PATH="$(cygpath -u "$JAVA_HOME")/bin:$PATH"
```

The equivalent for the current PowerShell window is `$env:Path = "$env:JAVA_HOME\bin;$env:Path"`.

Check the setup in this order:

1. Configure a Java 21 x64 JDK and point `JAVA_HOME` at it.
2. Verify the Maven runtime with `mvn -version`. It must report Java 21 and `arch: amd64`.
3. Verify the Java architecture with `java -version` and `javac -version`.
4. In VS Code user settings, not in this repository, set `java.configuration.runtimes` to that x64 JDK and mark it as the default JavaSE-21 runtime. Set `java.jdt.ls.java.home` to a JDK 21 that this VS Code Java extension can run.
5. Run **Maven: Reload All Maven Projects**, then **Java: Clean Java Language Server Workspace** once so VS Code drops an old unresolved `${javafx.platform}` classpath.
6. Confirm that the Problems panel is empty.
7. Run `mvn clean test`.
8. Run `mvn clean package`.
9. Run `mvn javafx:run` and confirm the BalletFlow welcome window.

`mvn test` can still print the unnamed-module JavaFX warning. That warning does not fail the build.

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

The Windows welcome window and the VS Code Problems panel were checked during Stage 01 review. The image files are not in the repository yet. When the sanitized screenshots are added, store them at `docs/screenshots/stage-01-welcome.png` and `docs/screenshots/stage-01-validation.png`. Remove personal email addresses, credentials, and unnecessary local paths before committing those images.

## What this stage intentionally leaves out

There is no database schema, no user login, and no school data entry. Those belong to later stages and need an explicit decision before they are added.
