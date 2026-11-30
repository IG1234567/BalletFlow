# Project plan

BalletFlow is a desktop system for a ballet school. The work is delivered in ten stages. A stage is finished only when its acceptance criteria have been checked and the next stage has explicit approval. Later stages in this document are a plan. They are not implemented in Stage 01.

The fixed technical decisions are Java 21, JavaFX, FXML, CSS, Maven, JUnit 5, and Git. MySQL 8 is reached through JDBC when Stage 02 starts. The project does not use Spring Boot or Hibernate. Credentials stay out of Git.

## Stage 01 — Project Foundation

Status: APPROVED. Independent technical review accepted this stage. This stage does not connect to a database. Stage 02 has not been started.

### Objective

Create a Maven JavaFX application that builds, passes a smoke test, and opens a welcome window titled BalletFlow.

### Scope

The Maven layout, the package structure, the welcome screen, JUnit 5, and the developer documents. JavaFX native libraries must resolve on Linux and on Windows, including Windows on ARM64 when Maven runs with a Java 21 x64 JDK. School records, SQL execution, and new screens are outside this stage.

### Deliverables

- `pom.xml` with Java 21, JavaFX 21.0.13, and JUnit 5
- Base package `com.balletflow` and the layer packages
- Welcome view in FXML, CSS, and `WelcomeController`
- `BalletFlowApplicationSmokeTest`
- README, architecture notes, this plan, learning objectives, and the Stage 01 report

### Acceptance criteria

- `mvn clean test` and `mvn clean package` succeed.
- The two smoke tests pass.
- `mvn javafx:run` shows the BalletFlow welcome window.
- JavaFX dependencies do not keep the literal classifier `${javafx.platform}`.
- The original SQL files remain unchanged.

### Testing requirements

Run `mvn clean test`, `mvn clean package`, and `mvn javafx:run`. Record the real result, including any JavaFX warning. Do not mark a Windows or VS Code check as done unless that check was performed.

### Approval gate

Stage 01 is approved. Stage 02 does not start until the user explicitly approves the start. Approval of Stage 01 is not approval to begin Stage 02.

## Stage 02 — Database Integration

Status: implemented, not approved. The schema and JDBC connection check are in the project. Approval waits for the owner's local MySQL validation. Stage 03 has not been started.

### Objective

Connect the application to MySQL 8 with JDBC and make the database setup repeatable.

### Scope

A schema and JDBC connection owned by the application. The original assignment files under `database/original/` stay untouched and are not executed as the application schema.

### Deliverables

- A project schema and a documented way to create it
- JDBC configuration that reads the connection from the environment, not from a committed password
- A connection check that can fail with a clear message

### Acceptance criteria

- The application can open and close a MySQL connection.
- No password is stored in Git.
- `database/original/my_project.sql` and `database/original/queries.sql` are byte-for-byte unchanged.

### Testing requirements

An automated test or a documented manual check proves that a connection succeeds against a local MySQL 8 server and that a wrong password is rejected. Record skipped database tests when MySQL is not available.

### Approval gate

Stage 03 waits for explicit approval after Stage 02 is reviewed.

## Stage 03 — Java Domain Model and OOP

Status: locked. This stage stays locked until Stage 02 has been approved.

### Objective

Represent the school concepts as Java domain objects with clear responsibilities.

### Scope

Classes in `com.balletflow.model`. Persistence and screens stay out of the model.

### Deliverables

- Domain types for the school concepts selected in the approved Stage 03 brief
- Constructors and accessors that keep objects consistent
- Unit tests for the model rules that do not need JavaFX or MySQL

### Acceptance criteria

- Model classes live in `com.balletflow.model`.
- They do not import JavaFX or JDBC.
- The model tests pass without a database.

### Testing requirements

JUnit 5 tests cover the model rules named in the Stage 03 brief. A rule without a test is listed as not covered.

### Approval gate

Stage 04 waits for explicit approval after Stage 03 is reviewed.

## Stage 04 — Repository and Service Layer

Status: locked. This stage stays locked until Stage 03 has been approved.

### Objective

Load and save the domain model through repositories and services.

### Scope

`com.balletflow.repository` uses JDBC and prepared statements. `com.balletflow.service` applies use cases. `com.balletflow.validation` and `com.balletflow.exception` carry input checks and application failures. Controllers stay thin.

### Deliverables

- Repository methods for the approved use cases
- Service methods that call validation and repositories
- Exceptions that describe a failed use case without swallowing the cause

### Acceptance criteria

- SQL uses parameters rather than string concatenation.
- A service does not open a JavaFX window.
- A repository does not depend on a controller.

### Testing requirements

Service tests can run with a fake repository. Repository tests run against MySQL when it is available and are reported as skipped, not passed, when it is not.

### Approval gate

Stage 05 waits for explicit approval after Stage 04 is reviewed.

## Stage 05 — JavaFX UI and Dashboard

Status: locked. This stage stays locked until Stage 04 has been approved.

### Objective

Replace the single welcome screen with a dashboard that navigates the approved school tasks.

### Scope

FXML, CSS, and controllers for the dashboard. The controllers call services. They do not embed SQL.

### Deliverables

- A dashboard scene and navigation between the approved views
- Controllers in `com.balletflow.controller`
- A smoke test that loads the dashboard view

### Acceptance criteria

- The dashboard opens from `mvn javafx:run`.
- A controller obtains data through a service.
- The welcome behavior from Stage 01 still has a visible path or an agreed replacement.

### Testing requirements

A JUnit smoke test loads the dashboard FXML. A manual check records that the window opens and the main navigation is visible.

### Approval gate

Stage 06 waits for explicit approval after Stage 05 is reviewed.

## Stage 06 — School Administration

Status: locked. This stage stays locked until Stage 05 has been approved.

### Objective

Let a user maintain the core school records selected for this stage.

### Scope

The administration screens and use cases for those records. Payments, attendance, and performance analytics are later stages.

### Deliverables

- Screens and services for the approved administration tasks
- Validation messages shown by the UI and enforced by the service
- Tests for the validation rules

### Acceptance criteria

- Invalid input is rejected before it is written.
- The original SQL assignment files are still unchanged.
- Existing dashboard navigation still opens.

### Testing requirements

Unit tests cover each validation rule. A manual pass records one successful save and one rejected save.

### Approval gate

Stage 07 waits for explicit approval after Stage 06 is reviewed.

## Stage 07 — Attendance and Payments

Status: locked. This stage stays locked until Stage 06 has been approved.

### Objective

Record attendance and payments for the approved school workflows.

### Scope

The data, services, and screens for attendance and payments. Reporting across seasons belongs to Stage 08.

### Deliverables

- Domain and persistence support for attendance and payments
- Screens to enter and review those records
- Tests for the calculation and validation rules

### Acceptance criteria

- An attendance or payment change goes through a service and a repository.
- Totals shown on screen match the tested calculation.
- Stage 06 administration screens still open.

### Testing requirements

JUnit tests cover the calculations with fixed example values. A manual check records one saved attendance entry and one saved payment.

### Approval gate

Stage 08 waits for explicit approval after Stage 07 is reviewed.

## Stage 08 — Performances, Analytics and Reports

Status: locked. This stage stays locked until Stage 07 has been approved.

### Objective

Show performances and summaries that help the school read its own records.

### Scope

Read-only reports and the performance records named in the approved Stage 08 brief. This stage does not add a new framework.

### Deliverables

- A performance model and the queries that feed the reports
- Screens that present the approved summaries
- Tests for the summary calculations

### Acceptance criteria

- A report number can be traced to a tested calculation or query.
- Reports do not write records as a side effect of opening the screen.
- Earlier data-entry screens still pass their tests.

### Testing requirements

Unit tests cover the summary rules. A manual check records that each approved report opens with the sample data.

### Approval gate

Stage 09 waits for explicit approval after Stage 08 is reviewed.

## Stage 09 — Testing, Security and Quality

Status: locked. This stage stays locked until Stage 08 has been approved.

### Objective

Harden the finished features before the public portfolio release.

### Scope

Broader automated tests, a review of secrets and SQL injection risks, and a GitHub Actions build. New school features are out of scope unless a test exposes a defect.

### Deliverables

- A CI workflow that runs the tests
- A written security check of configuration, SQL, and logged errors
- Fixes for defects found by that check

### Acceptance criteria

- CI runs `mvn test` on a clean checkout.
- The repository contains no committed password or token.
- Known skipped tests are listed in the stage report.

### Testing requirements

The stage report quotes the CI result and the local `mvn clean test` result. Failed checks stay visible until they pass or are explicitly deferred.

### Approval gate

Stage 10 waits for explicit approval after Stage 09 is reviewed.

## Stage 10 — GitHub Portfolio Release

Status: locked. This stage stays locked until Stage 09 has been approved.

### Objective

Present BalletFlow as a finished portfolio project on GitHub.

### Scope

Release notes, a final README, a tagged release, and a static GitHub Pages presentation. The release describes what was built. It does not add a new product feature.

GitHub Pages will be a static project presentation website. It will not run the JavaFX desktop application. It will not publish database credentials or private database records. None of this stage is implemented now.

### Deliverables

- A professional GitHub repository
- A portfolio-quality README that matches the shipped behavior
- Application screenshots
- Architecture diagrams
- A database ER diagram
- Java learning objectives
- Demonstration instructions
- A GitHub Release
- A downloadable application distribution
- A GitHub Pages portfolio presentation
- A project features and technology overview
- A final stage report with the commands a reviewer can run

### Acceptance criteria

- A new clone can build and launch the application from the README.
- The tag points at the reviewed commit.
- The ten stage reports are present.

### Testing requirements

The release checklist repeats `mvn clean test`, `mvn clean package`, and `mvn javafx:run` on the tagged commit and records the results.

### Approval gate

The release is published only after explicit approval of Stage 10.
