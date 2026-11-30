# Stage 01 report — project foundation

## Goal

Create a Maven JavaFX application that compiles, passes a smoke test, and opens a welcome window titled BalletFlow. Do not add school records, SQL execution, or a framework.

The first foundation commit is `5fc78a9`, message `feat: initialize BalletFlow JavaFX project`. This report also records the review fix for JavaFX dependency resolution and the ten-stage roadmap.

## Original problem

VS Code reported six problems. Four of them were unresolved Maven dependencies:

- `org.openjfx:javafx-graphics:jar:${javafx.platform}:21.0.13`
- `org.openjfx:javafx-base:jar:${javafx.platform}:21.0.13`
- `org.openjfx:javafx-fxml:jar:${javafx.platform}:21.0.13`
- `org.openjfx:javafx-controls:jar:${javafx.platform}:21.0.13`

The classifier was the literal text `${javafx.platform}`. Two further Java build-path errors were reported in that review. Their exact messages were not available in this environment. Cleaning the Java language server workspace and reloading Maven did not remove the four dependency errors.

The development machine for that review is Windows on ARM64. The supported runtime is a Java 21 x64 JDK, the JavaFX 21 Windows x64 natives, and Maven running on that x64 JDK.

## Confirmed root cause

`org.openjfx:javafx-controls:21.0.13` is a POM. It depends on the same artifact with `<classifier>${javafx.platform}</classifier>`. The property is set only by an OS profile in the parent `org.openjfx:javafx:21.0.13`.

That parent has a profile for Windows with `arch=amd64`, which sets `javafx.platform` to `win`. It has no profile for Windows with `arch=aarch64`. A request for `javafx-controls-21.0.13-win-aarch64.jar` returns HTTP 404 from Maven Central. `win`, `linux`, `linux-aarch64`, `mac`, and `mac-aarch64` exist.

On a Windows ARM64 JDK, no OpenJFX profile matches, so the classifier stays `${javafx.platform}`. Maven and VS Code then look for jars that do not exist. Forcing `-Djavafx.platform=win` downloads x64 DLLs. An ARM64 JVM cannot load them. The failure is an architecture mismatch in the published JavaFX 21.0.13 artifacts, not a defect in the welcome-screen Java code.

A property of the same name in the consuming POM does not change Maven's resolution of the OpenJFX POM. This was checked: with `<javafx.platform>win</javafx.platform>` in the project, `help:evaluate` printed `win` and `dependency:tree` on Linux still selected the `linux` jars. The dependency POM uses its own OS profile, or a user property such as `-Djavafx.platform`.

This validation environment is Linux x86-64, not the Windows machine. `where.exe` is not installed here. `which` and `readlink` were used instead. There is no VS Code installation and no `java.configuration.runtimes` or `java.jdt.ls.java.home` value to inspect. `JAVA_HOME` is unset. `java` and Maven both use `/usr/lib/jvm/java-21-openjdk-amd64`, which is an x86-64 JDK, so they are not using two different runtimes on this machine.

## Selected technical solution

The project now sets `javafx.platform` with its own OS profiles and depends on the classified jars directly. Transitive copies from the OpenJFX POM are excluded, so the unresolved `${javafx.platform}` coordinate is not part of the tree.

| Runtime | Profile | Classifier |
| --- | --- | --- |
| Linux x64 (`amd64` or `x86_64`) | `javafx-linux-x64` or `javafx-linux-x64-alias` | `linux` |
| Linux ARM64 | `javafx-linux-aarch64` | `linux-aarch64` |
| Windows x64 (`amd64` or `x86_64`) | `javafx-windows-x64` or `javafx-windows-x64-alias` | `win` |
| Windows ARM64 | `javafx-windows-aarch64` | `win` |
| macOS x64 | `javafx-mac-x64` | `mac` |
| macOS ARM64 | `javafx-mac-aarch64` | `mac-aarch64` |

No absolute JDK path is committed. The Windows classifier is not global: a Linux build activates the Linux profile. The `win` jar remains an x64 native library, so Windows on ARM64 must still run Maven and the application with a Java 21 x64 JDK.

## Files changed

- `pom.xml` — OS profiles and direct classified JavaFX dependencies
- `README.md` — Windows ARM64 runtime instructions and the ten-stage roadmap
- `AGENTS.md` — contributor rules
- `docs/architecture.md` — JavaFX classifier decision
- `docs/project-plan.md` — approved ten-stage roadmap
- `docs/java-learning-objectives.md` — platform-classifier objective and roadmap names
- `docs/stage-reports/stage-01.md` — this report
- `docs/stage-reports/stage-01-validation.txt` — command log for this review

No Java application source file changed. `database/original/my_project.sql` and `database/original/queries.sql` were not modified, executed, replaced, or deleted.

## Java and Maven versions

Commands run in this environment on 30 November 2026. Times below are Europe/Kyiv (UTC+2).

`java -version`

```text
openjdk version "21.0.13.0.3" 2026-10-24
OpenJDK Runtime Environment (build 21.0.13.0.3+1-1-24.04.1-Ubuntu)
OpenJDK 64-Bit Server VM (build 21.0.13.0.3+1-1-24.04.1-Ubuntu, mixed mode, sharing)
```

`javac -version`

```text
javac 21.0.13.0.3
```

`mvn -version`

```text
Apache Maven 3.8.7
Java version: 21.0.13.0.3, vendor: Ubuntu, runtime: /usr/lib/jvm/java-21-openjdk-amd64
OS name: "linux", version: "6.12.113+", arch: "amd64", family: "unix"
```

## Runtime architecture

- Machine reported by `uname -m`: `x86_64`
- `os.arch` from the JVM: `amd64`
- `sun.arch.data.model`: `64`
- `java` binary: ELF 64-bit LSB executable, x86-64
- `JAVA_HOME`: unset
- Maven runtime: the same x86-64 JDK as `java`
- Active profile on this machine: `javafx-linux-x64`
- Resolved classifier: `linux`

Simulated with `MAVEN_OPTS` only to check profile selection. These were not Windows or ARM64 processes:

- `os.name=Windows` and `os.arch=aarch64` activated `javafx-windows-aarch64` and resolved `win`
- `os.name=Windows` and `os.arch=amd64` activated `javafx-windows-x64` and resolved `win`
- `os.name=Linux` and `os.arch=aarch64` activated `javafx-linux-aarch64` and resolved `linux-aarch64`

## Commands executed

`where.exe java` and `where.exe mvn` failed because `where.exe` is not installed. The Linux equivalents were `which java`, `which javac`, `which mvn`, and `readlink -f "$(command -v java)"`.

Also run:

- `mvn help:active-profiles`
- `mvn help:evaluate -Dexpression=javafx.platform`
- `mvn dependency:tree -Dincludes=org.openjfx`
- the three `MAVEN_OPTS` simulations above
- `mvn clean test`
- `mvn clean package`
- `mvn javafx:run`
- `sha256sum` on both original SQL files

The combined log is `docs/stage-reports/stage-01-validation.txt`.

## Actual test results

`mvn clean test` finished at 22:43 Europe/Kyiv with `BUILD SUCCESS` in 1.776 seconds.

```text
Tests run: 2, Failures: 0, Errors: 0, Skipped: 0
```

JavaFX printed this non-fatal warning during the test:

```text
WARNING: Unsupported JavaFX configuration: classes were loaded from 'unnamed module @2de8284b'
```

No test was skipped. No test failed.

## Actual build results

`mvn clean package` finished at 22:43 Europe/Kyiv with `BUILD SUCCESS` in 1.728 seconds. It ran the same two tests again, with the same counts, and wrote `target/balletflow-0.1.0-SNAPSHOT.jar`.

On this Linux x64 run the dependency tree was:

```text
org.openjfx:javafx-base:jar:linux:21.0.13:compile
org.openjfx:javafx-graphics:jar:linux:21.0.13:compile
org.openjfx:javafx-controls:jar:linux:21.0.13:compile
org.openjfx:javafx-fxml:jar:linux:21.0.13:compile
```

The literal classifier `${javafx.platform}` does not appear in that tree.

## Actual UI verification

`mvn javafx:run` was started on this Linux desktop. A window opened with client size 840 by 520. The title bar read `BalletFlow`. The heading read `BalletFlow`. The subtitle read `Ballet School Management System`. A short burgundy mark was visible above the heading.

This was not a Windows launch. The Windows x64 JDK path was not executed here.

## Remaining VS Code diagnostics

BLOCKED. VS Code is not installed in this environment, and the Windows VS Code Problems panel was not opened. `java.configuration.runtimes` and `java.jdt.ls.java.home` were not present to inspect.

The four reported coordinates came from the old transitive POM dependencies. Those coordinates are no longer in the Maven tree. That does not by itself prove the open VS Code window has refreshed. After pulling this change, run **Java: Clean Java Language Server Workspace** once, with the x64 JDK selected as the JavaSE-21 runtime.

## Git identity verification

Recorded with the commit for this fix. The repository-local name and email are set to the identity already used by `IG1234567` on `main` commit `30f5991`. Global Git configuration was not changed. `gh auth status` on this machine reports the account `cursor`, not `IG1234567`. The push credential's user endpoint returned HTTP 403, so this environment cannot prove that the push token is the user account.

## Known limitations

- Windows on ARM64 still needs a Java 21 x64 JDK to load the `win` natives. Resolving the `win` jars does not make them loadable by an ARM64 JVM.
- `mvn test` still prints the unnamed-module JavaFX warning. The tests pass.
- `java -jar` on the packaged jar does not start JavaFX. Use `mvn javafx:run`.
- The VS Code Problems panel was not rechecked on Windows.
- GitHub Actions is planned for Stage 09 and is not added in Stage 01.
- Branch `add-database-sql` was inspected and not merged. Its tip `b0ef4ef` documents an earlier environment-only attempt and is not part of this commit.

## Original SQL files

Checksums before and after this change:

```text
7faf860798449e1dfff53447f660e662803f1b9f584369a28ba0de817e394a0e  database/original/my_project.sql
8c9c04b690f5b4a0fe353d0fc135f1946f35925ceaeab4bb66236dd84f287d88  database/original/queries.sql
```

## Stop

Stage 01 remains under review. Stage 02 has not been started.
