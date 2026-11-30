# Stage 01 report — project foundation

## Goal

Create a Maven JavaFX application that compiles, passes a smoke test, and opens a welcome window titled BalletFlow. Do not add school records, SQL execution, or a framework.

The first foundation commit is `5fc78a9`, message `feat: initialize BalletFlow JavaFX project`. This report also records the review fix for JavaFX dependency resolution and the ten-stage roadmap.

## Closure status

Stage 01 is approved. The sections below keep the earlier Linux review as a historical record. Later sections add the user-provided Windows results and a separate closure check run in this Linux environment. Stage 02 has not been started.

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

Historical status at the time of the Linux review: BLOCKED. VS Code was not installed in that environment, and the Windows VS Code Problems panel had not been opened. `java.configuration.runtimes` and `java.jdt.ls.java.home` were not present to inspect.

The four reported coordinates came from the old transitive POM dependencies. Those coordinates are no longer in the Maven tree. That fact alone did not prove the open VS Code window had refreshed.

Current status: resolved on the user's machine. The user-provided Windows evidence below reports VS Code 0 errors, 0 warnings, and Java: Ready. This remote environment still has no VS Code installation, so the Problems panel was not opened again here.

## Git identity verification

Recorded with the commit for this fix. The repository-local name and email are set to the identity already used by `IG1234567` on `main` commit `30f5991`. Global Git configuration was not changed. `gh auth status` on this machine reports the account `cursor`, not `IG1234567`. The push credential's user endpoint returned HTTP 403, so this environment cannot prove that the push token is the user account.

## Historical problems and earlier limitations

These were true during the first review. They are kept so the failure record stays visible.

- VS Code showed four dependencies whose classifier was the literal text `${javafx.platform}`, plus two Java build-path errors.
- OpenJFX 21.0.13 has no Windows ARM64 profile and no `win-aarch64` jar.
- This Linux environment could not open the Windows VS Code Problems panel.
- `gh auth status` in this environment reported the account `cursor`, and the user endpoint returned HTTP 403.
- Branch `add-database-sql` was inspected and not merged. Its tip `b0ef4ef` documents an earlier environment-only attempt and is not part of the fix commit.

## Resolved problems

Resolved by the project profiles and by the user's local Windows validation. The Windows results are user-provided evidence. This remote environment did not execute those Windows commands.

- Windows JavaFX launch: the user ran `mvn javafx:run` with the `win` classifier and confirmed the welcome window.
- VS Code dependency resolution: the user reports the JavaFX dependencies resolved under a Java 21 x64 JDK.
- VS Code Problems panel: the user reports 0 errors and 0 warnings.
- Local Java runtime compatibility: the user reports Microsoft Java 21.0.13.1 x64, JVM architecture `amd64`.
- Local GitHub authentication: the user reports GitHub CLI account `IG1234567` through the GitHub keyring over HTTPS. That evidence describes the user's machine. It does not change the account observed in this remote environment.

## Current known limitations

- Windows on ARM64 still needs a Java 21 x64 JDK to load the selected JavaFX `win` libraries. Resolving those jars does not make them loadable by an ARM64 JVM.
- JavaFX tests still print a non-fatal warning that classes were loaded from the unnamed module. The tests pass. The warning is not hidden.
- The generated jar is not a standalone application distribution. `mvn javafx:run` launches the window. Final packaging belongs to Stage 10.
- GitHub Actions is not implemented. It belongs to Stage 09.
- The portfolio release, including a downloadable distribution and the GitHub Pages presentation, belongs to Stage 10.
- macOS and Linux ARM64 profiles are configured. They were not executed in this closure check, so they are not claimed as tested.
- The user-provided Windows screenshot and the VS Code screenshot are not stored in this repository yet. See the screenshot section below.

## Original SQL files

Checksums before and after this change:

```text
7faf860798449e1dfff53447f660e662803f1b9f584369a28ba0de817e394a0e  database/original/my_project.sql
8c9c04b690f5b4a0fe353d0fc135f1946f35925ceaeab4bb66236dd84f287d88  database/original/queries.sql
```

## Final Windows local validation

This section records evidence supplied by the user. A remote agent did not personally execute these Windows commands and did not personally open the Windows VS Code window.

| Item | User-provided value |
| --- | --- |
| Operating system | Windows 11 ARM64 |
| Application runtime | Microsoft Java 21.0.13.1 x64 |
| Maven | Apache Maven 3.8.7 |
| JVM architecture | amd64 |
| JavaFX | 21.0.13 |
| Resolved JavaFX classifier | win |
| VS Code | 0 errors, 0 warnings, Java: Ready |

`mvn clean test` on that machine:

```text
BUILD SUCCESS
Tests run: 2
Failures: 0
Errors: 0
Skipped: 0
Total time: 6.677 seconds
```

`mvn clean package` on that machine:

```text
BUILD SUCCESS
Tests run: 2
Failures: 0
Errors: 0
Skipped: 0
Total time: 9.011 seconds
```

Generated artifact reported by the user: `target/balletflow-0.1.0-SNAPSHOT.jar`.

`mvn javafx:run` on that machine:

```text
BUILD SUCCESS
Total time: 8.445 seconds
```

Visual application verification: PASS, from the user's description of the screenshot. The described window showed the title BalletFlow, the heading BalletFlow, the subtitle Ballet School Management System, a cream background, a burgundy decorative accent, and a rendered JavaFX interface. The image file itself was not available in this environment, so it is not stored under `docs/screenshots/`.

## Closure regression in this Linux environment

These commands were executed in the remote Linux environment on 30 November 2026. Times in the prose are Europe/Kyiv (UTC+2). Maven's own `Finished at` lines are UTC. This run does not replace the Windows evidence above.

Environment:

```text
openjdk version "21.0.13.0.3" 2026-10-24
Apache Maven 3.8.7
Java version: 21.0.13.0.3, vendor: Ubuntu, runtime: /usr/lib/jvm/java-21-openjdk-amd64
OS name: "linux", version: "6.12.113+", arch: "amd64", family: "unix"
```

`mvn help:evaluate -Dexpression=javafx.platform` printed `linux`. The launch command used the classified jars `javafx-base`, `javafx-controls`, `javafx-fxml`, and `javafx-graphics` at version 21.0.13 with classifier `linux`.

`mvn clean test` finished at 23:04 Europe/Kyiv with `BUILD SUCCESS` in 1.687 seconds.

```text
Tests run: 2, Failures: 0, Errors: 0, Skipped: 0
WARNING: Unsupported JavaFX configuration: classes were loaded from 'unnamed module @2de8284b'
```

No test failed. No test was skipped. The unnamed-module warning was printed and is non-fatal.

`mvn clean package` finished at 23:04 Europe/Kyiv with `BUILD SUCCESS` in 1.549 seconds. It ran the same two tests with the same counts and wrote `target/balletflow-0.1.0-SNAPSHOT.jar` (9435 bytes).

`mvn javafx:run` opened a window titled `BalletFlow` at 840 by 520. The heading read BalletFlow. The subtitle read Ballet School Management System. The background was cream and the short accent above the heading was burgundy. The window was closed from its title bar. Maven then printed `BUILD SUCCESS` in 16.225 seconds, finished at 23:05 Europe/Kyiv.

The same tests were repeated immediately before this documentation commit. `mvn clean test` finished at 23:20 Europe/Kyiv with `BUILD SUCCESS` in 1.659 seconds. `mvn clean package` finished at 23:20 Europe/Kyiv with `BUILD SUCCESS` in 1.730 seconds. Both runs reported 2 tests, 0 failures, 0 errors, and 0 skipped, and both printed the unnamed-module warning. The command log is `docs/stage-reports/stage-01-closure-validation.txt`.

## Original SQL files at closure

Checked again on 30 November 2026. The files were not modified and were not executed. Both checksums match the values recorded before the JavaFX fix. There is no line-ending discrepancy to investigate.

```text
7faf860798449e1dfff53447f660e662803f1b9f584369a28ba0de817e394a0e  database/original/my_project.sql
8c9c04b690f5b4a0fe353d0fc135f1946f35925ceaeab4bb66236dd84f287d88  database/original/queries.sql
```

## Screenshots

PENDING. No user-provided image file was available in this environment. No placeholder image was created.

Add the real files, after removing personal email addresses, credentials, and unnecessary local paths:

- `docs/screenshots/stage-01-welcome.png` for the Windows BalletFlow window
- `docs/screenshots/stage-01-validation.png` for the sanitized VS Code Problems panel

The Linux window checked above was observed in this environment. It is not a substitute for those two files.

## Git identity at closure

Checked in this remote environment on 30 November 2026. No token is recorded here. Global Git configuration was not changed.

| Check | Result in this environment |
| --- | --- |
| `git var GIT_AUTHOR_IDENT` | Name `IG1234567`. The email is the address already used by that account on commit `30f5991`. |
| `git var GIT_COMMITTER_IDENT` | Same name and email as the author identity. |
| `git remote -v` | Repository `https://github.com/IG1234567/BalletFlow`. The push URL uses an integration access token. The token is not recorded. |
| `git branch --show-current` | `main` |
| `git status` before the closure edits | Clean, up to date with `origin/main` at `34bfaa3` |
| `gh auth status` | Active account `cursor`, protocol HTTPS. This is not `IG1234567`. |
| `gh api user --jq .login` | HTTP 403, `Resource not accessible by integration` |

The user's separate local evidence, which was not re-executed here, says the Git author and committer are `IG1234567`, GitHub CLI is `IG1234567` through the GitHub keyring over HTTPS, the remote is `https://github.com/IG1234567/BalletFlow.git`, the branch observed then was `add-database-sql`, the working tree was clean, and that branch was up to date with `origin/add-database-sql`.

A matching author name in this environment does not prove that the push credential belongs to `IG1234567`. The active GitHub account here is `cursor`.

The owner then approved a working-branch publication. The closure documents are committed on `cursor/javafx-dependency-fix-f98d`, whose parent is `34bfaa3`. The author and committer of that documentation commit are the authenticated remote account, not `IG1234567`. This update does not rewrite `main`, force-push, delete branches, or merge. At the time of the update, `origin/main` was `a6b4906`, the original three-commit history, and that branch was left unchanged. The owner consolidates `main` locally into one commit.

## Closure acceptance

| Criterion | Status | Evidence |
| --- | --- | --- |
| Java runtime compatibility | PASS | User: Microsoft Java 21.0.13.1 x64 on Windows 11 ARM64. This environment: Ubuntu OpenJDK 21.0.13.0.3, `amd64`. |
| Maven build | PASS | User and this environment both report `BUILD SUCCESS` for test and package. |
| JavaFX dependencies | PASS | User: classifier `win`. This environment: classifier `linux`. The literal `${javafx.platform}` coordinate is not the selected classifier. |
| Automated tests | PASS | 2 tests, 0 failures, 0 errors, 0 skipped, on both reported runs. The unnamed-module warning remains. |
| JAR packaging | PASS | `target/balletflow-0.1.0-SNAPSHOT.jar` was produced on both reported runs. |
| Visual application verification | PASS | User-described Windows window and the Linux window observed here. The Windows image file is not in the repository. |
| VS Code diagnostics | PASS | User-provided: 0 errors, 0 warnings, Java: Ready. Not reopened in this environment. |
| Original SQL integrity | PASS | Both SHA-256 checksums match the previously recorded values. |
| Documentation completeness | PASS | Closure documents updated. Screenshot files remain PENDING. |
| Ten-stage roadmap | PASS | `docs/project-plan.md` keeps the approved ten stages. Stage 01 is APPROVED. Stage 02 is READY and not started. |
| Git author of the working-branch closure commit | PASS | Reported as the authenticated remote account. It is not `IG1234567`. |
| Git committer of the working-branch closure commit | PASS | Same authenticated remote account. It is not `IG1234567`. |
| GitHub authentication on the user's machine | PASS | User-provided: account `IG1234567`, GitHub keyring, HTTPS. |
| GitHub authentication in this environment | PASS | Active account is `cursor`. That account is used only for the working branch and is named in this report. |
| Final `main` consolidation | PENDING | The owner creates one local commit, `Stage 1 Project Foundation`, as `IG1234567`. |
| Working-branch publication | PENDING verification | This commit is made for `cursor/javafx-dependency-fix-f98d`. It does not change `main`. The push result is checked after the commit. |
| Screenshot files | PENDING | Add the two sanitized files named above. |
| Remaining limitations | PASS | The five current limitations are listed and are not claimed as finished work. |

## Confirmed local Windows results

The owner confirmed these results on the Windows machine after Stage 01 was approved. They are separate from the Linux runs recorded above. This remote environment did not repeat the Windows commands.

| Check | Confirmed local result |
| --- | --- |
| Operating system | Windows 11 ARM64, using a Java 21 x64 JDK |
| Java | 21 x64 |
| Maven | 3.8.7 |
| JavaFX | 21.0.13 |
| VS Code | 0 errors and 0 warnings |
| Automated tests | 2 passed |
| `mvn test` | `BUILD SUCCESS` |
| `mvn package` | `BUILD SUCCESS` |
| Welcome window | Visually verified |
| Working tree | Clean |
| Local GitHub account | `IG1234567` |

The local GitHub account is the account on the owner's machine. It is not the account used by a remote agent. Earlier remote pushes from this environment were authenticated as `cursor` when `gh auth status` was checked here. The consolidated `main` commit `0ea0359` was created by the owner. Its author and committer are `IG1234567`, which this report records from `git log` after `main` was fetched. That does not mean a remote agent was authenticated as `IG1234567`.

## Stop

Stage 01 is approved. Stage 02 is a separate change. GitHub Pages remains a Stage 10 deliverable and is not part of Stage 01.
