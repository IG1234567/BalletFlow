# Project plan

BalletFlow is a desktop system for a ballet school: people, classes, and the records that connect them. The work is delivered in stages. Each stage should compile, pass its tests, and stay understandable before the next one starts.

## Stage 01 — Project foundation

Status: implemented in this branch.

- Maven project for Java 21
- Base package `com.balletflow` and the layer packages
- JavaFX welcome window that displays BalletFlow
- JUnit 5 smoke test
- Developer documentation and the commands to build, test, and launch

Stage 01 stops at the welcome window. It is not a school register yet.

## Later stages

These stages are a plan, not code. None of them should start without an explicit decision to leave Stage 01.

| Stage | Planned focus |
| --- | --- |
| 02 | Domain model for the school concepts the application must store |
| 03 | MySQL schema and JDBC repositories |
| 04 | Services, validation, and application exceptions |
| 05 | JavaFX screens for the daily school tasks |
| 06 | Broader automated tests and a GitHub Actions build |

The exact use cases for Stages 02 and later still need to be chosen. Likely records are students, teachers, classes, and enrollment. That list is a starting point for discussion, not a commitment to tables or screens.

## Decisions already fixed

- Java 21, JavaFX, FXML, CSS, Maven, JUnit 5, and Git
- MySQL 8 and JDBC when the database stage begins
- No Spring Boot
- No Hibernate or another ORM
- No credentials in Git

## Stage gate

Stage 02 waits for explicit approval. Until that approval, changes should correct Stage 01 only.
