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

## Windows ARM64 compatibility follow-up — 2026-11-30

### Original problem and root cause

The development machine runs Windows 11 on ARM64. Its original Microsoft JDK 21.0.12.1 was ARM64, while the JavaFX 21.0.13 Windows native artifacts available from the published Maven dependencies use the `win` x64 classifier. The OpenJFX parent POM selects that classifier based on the architecture of the JVM running Maven.

With the ARM64 JDK, the JavaFX platform property was unresolved, and Maven reported dependencies with the literal classifier `${javafx.platform}`. Forcing `-Djavafx.platform=win` fetched x64 DLLs, but the ARM64 JVM could not load them: the logs reported `Can't load AMD 64-bit .dll on a ARM 64-bit platform`, followed by `No toolkit found`. The failure was an architecture mismatch, not an application source or SQL issue.

### Environment and selected solution

- Windows reports `Arm64`; the machine is Windows 11 Pro, build 26300. Windows 11 on ARM supports x64 application emulation. The verified x64 JDK also ran successfully on this host.
- Kept the existing ARM64 JDK installed.
- Installed Microsoft Build of OpenJDK 21.0.13.1 x64 in the user's tools directory from Microsoft's official download, and verified the downloaded ZIP against Microsoft's SHA-256 checksum.
- Set user-level `JAVA_HOME` to the x64 JDK. Maven 3.8.7 is installed under the user's tools directory and is available on the user PATH.
- The machine-level `JAVA_HOME` and machine PATH still point to the ARM64 JDK. Consequently, an unadjusted shell can resolve ARM64 `java.exe` first even though Maven uses the x64 runtime from `JAVA_HOME`. Prepend `$JAVA_HOME/bin` to the current shell PATH when `java` or `javac` must also run as x64; see the Windows ARM64 instructions in the README.
- Selected Option A: Java 21 x64 with JavaFX 21 Windows x64 under Windows emulation. No POM or application architecture change was needed.

Windows x64 emulation reference: [How emulation works on Arm](https://learn.microsoft.com/en-us/windows/arm/apps-on-arm-x86-emulation).

### Project configuration review

`pom.xml` was reviewed and left unchanged:

- Java compiler release: 21
- JavaFX controls and FXML: 21.0.13, with platform-native dependencies selected by their published POMs
- JUnit Jupiter: 5.14.5, test scope
- Maven Surefire: 3.5.6
- JavaFX Maven plugin: 0.0.8
- Application main class: `com.balletflow.BalletFlowApplication`

With the x64 JDK, `mvn dependency:tree -Dincludes=org.openjfx:*` resolved `javafx-controls`, `javafx-graphics`, `javafx-base`, and `javafx-fxml` with the `win` classifier. No machine-specific paths or classifier overrides are committed.

### Files changed for this follow-up

- `README.md` — added Windows ARM64 setup and current-shell PATH instructions.
- `docs/stage-reports/stage-01.md` — recorded the root cause, chosen environment, configuration review, and validation status.
- `pom.xml` — not changed.

### Validation on this machine

Commands were run on 2026-11-30 with `JAVA_HOME` and the current process PATH set to the Microsoft x64 JDK:

| Check | Result |
| --- | --- |
| `java -version`, `javac -version`, `mvn -version` | PASS — Microsoft OpenJDK 21.0.13.1, `os.arch=amd64`; Maven 3.8.7 reports the same x64 runtime. |
| Git Bash PATH verification | PASS — user confirmed the `$JAVA_HOME/bin` PATH adjustment makes `java`, `javac`, and Maven resolve to Java 21 x64. |
| `mvn dependency:tree -Dincludes=org.openjfx:*` | PASS — all four JavaFX modules resolve with the `win` classifier. |
| `mvn clean test` | PASS — 2 tests, 0 failures, 0 errors, 0 skipped. The unnamed-module JavaFX warning was non-fatal. |
| `mvn clean package` | PASS — the same 2 tests passed and `target/balletflow-0.1.0-SNAPSHOT.jar` was created. |
| JavaFX application launch and visible welcome window | PASS — user ran `mvn javafx:run` and confirmed the BalletFlow window appeared. The exact window title and subtitle were not transcribed. |
| Git identity and push | PENDING — the user confirmed the configured email is verified for `IG1234567`; GitHub CLI authentication also matches. Repository-local identity will be set to these confirmed values. Commit and push still require separate explicit approval. |

### Reproduction

1. On Windows 11 ARM64, install a Java 21 x64 JDK from a trusted vendor and verify its published checksum. Keep any existing ARM64 JDK if needed.
2. Set user-level `JAVA_HOME` to the x64 JDK. Restart VS Code so new terminals inherit the user environment.
3. In Git Bash, run `export PATH="$(cygpath -u "$JAVA_HOME")/bin:$PATH"` so standalone `java` and `javac` resolve to x64 as well. This was confirmed in the user's Git Bash session on 2026-11-30.
4. Confirm `java -XshowSettings:properties -version` reports `os.arch = amd64` and `mvn -version` reports the x64 JDK.
5. From the project root, run `mvn clean test`, `mvn clean package`, and `mvn javafx:run`. Confirm the window title and heading are `BalletFlow`, and the subtitle is `Ballet School Management System`.

## Manual verification

1. Install JDK 21 and Maven 3.8 or newer.
2. In the repository root, run `mvn clean test` and confirm the build ends with `BUILD SUCCESS`.
3. Run `mvn javafx:run`.
4. Confirm that the window title is `BalletFlow` and that the heading on the page is `BalletFlow`.
5. Confirm the line under the heading reads `Ballet School Management System`.
6. Close the window.

## Stop

Stage 01 ends here. Stage 02 needs explicit approval.
