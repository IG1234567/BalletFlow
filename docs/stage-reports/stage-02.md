# Stage 02 report — database integration

## Objective

Add a repeatable MySQL schema for BalletFlow and a JDBC connection check. Do not add school screens, repositories, or Stage 03 domain classes.

## Scope

The application database is `balletflow`. It follows the final table shape in `database/original/my_project.sql`. The original assignment files were not executed. The assignment creates `my_project_check`. It does not create a database named `ballet_school`, so nothing in this stage drops or alters `ballet_school`.

The welcome window does not open a connection.

## Architecture decisions

- JDBC through the official MySQL Connector/J `9.4.0`. Maven resolved that version during this stage. Connector/J 9.4 supports Java 21 and MySQL 8, and it is not an ORM.
- No Spring Boot, Hibernate, JPA, or Lombok.
- `DatabaseConfig` reads `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, and `DB_PASSWORD`. The first three default to `localhost`, `3306`, and `balletflow`. The username and password have no default and are not stored in Git.
- `DatabaseConnection.open` returns one connection. The caller closes it with try-with-resources. There is no pool and no global connection.
- A refused login becomes a checked `DatabaseException`. The message names the host, port, and database. It does not include the password.
- The schema scripts use `CREATE DATABASE IF NOT EXISTS` and `CREATE TABLE IF NOT EXISTS`. They contain no `DROP DATABASE`. Seed scripts insert a missing primary key and do not update an existing row. They do not use `INSERT IGNORE`, because that statement can hide a data error as a warning.
- The table `class` keeps the assignment name and is quoted. `CLASS` is not a reserved word in MySQL 8. The quotes do not rename the table.

## Files created

- `database/README.md`
- `database/schema/01-create-database.sql`
- `database/schema/02-create-tables.sql`
- `database/schema/03-seed-reference-data.sql`
- `database/schema/04-seed-demo-data.sql`
- `database/verification/verify-schema.sql`
- `docs/database-design.md`
- `docs/stage-reports/stage-02.md`
- `docs/stage-reports/stage-02-validation.txt`
- `src/main/java/com/balletflow/config/DatabaseConfig.java`
- `src/main/java/com/balletflow/config/DatabaseConnection.java`
- `src/main/java/com/balletflow/config/DatabaseHealth.java`
- `src/main/java/com/balletflow/config/DatabaseHealthCheck.java`
- `src/main/java/com/balletflow/exception/DatabaseException.java`
- `src/test/java/com/balletflow/config/DatabaseConfigTest.java`
- `src/test/java/com/balletflow/config/DatabaseIntegrationTest.java`

## Files modified

- `pom.xml` — MySQL Connector/J dependency only. The JavaFX profiles are unchanged.
- `README.md`
- `docs/architecture.md`
- `docs/project-plan.md`
- `docs/java-learning-objectives.md`
- `docs/stage-reports/stage-01.md` — appended the confirmed Windows results. The Linux results remain.
- `src/main/java/com/balletflow/config/package-info.java`
- `src/main/java/com/balletflow/exception/package-info.java`

## Schema analysis

The original script contains all 15 expected tables: `student`, `teacher`, `studio`, `class`, `attendance`, `student_status`, `ballet_level`, `class_type`, `payment_type`, `payment_status`, `payment`, `ballet_scene`, `target_type`, `preparation_status`, and `preparation`.

The final student table has no `age` column. The assignment adds `age`, checks it, and then drops both the check and the column. Payments use `DECIMAL(10,2)`. Class times use `DATETIME`. The details and the ER diagram are in `docs/database-design.md`.

## SQL verification

BLOCKED in this environment. The `mysql` client is not installed, and no MySQL server was reachable. `database/verification/verify-schema.sql` was not executed. No table count, foreign key, or row count from a live database is claimed.

## Unit tests

`mvn clean test` finished at 23:48 Europe/Kyiv on 30 November 2026. Maven's `Finished at` line is `2026-11-30T21:48:51Z`.

```text
DatabaseConfigTest: Tests run: 8, Failures: 0, Errors: 0, Skipped: 0
BUILD SUCCESS
Total time: 1.827 s
```

## Integration tests

SKIPPED. All five methods in `DatabaseIntegrationTest` were skipped because MySQL could not be reached and `DB_USER` / `DB_PASSWORD` are not set in this environment.

```text
Tests run: 5, Failures: 0, Errors: 0, Skipped: 5
```

Run them locally after the schema scripts:

```bash
export DB_HOST=localhost
export DB_PORT=3306
export DB_NAME=balletflow
export DB_USER=your_mysql_user
export DB_PASSWORD=your_mysql_password
mvn test -Dtest=DatabaseIntegrationTest
```

## Regression

The same `mvn clean test` run also executed the Stage 01 smoke tests:

```text
BalletFlowApplicationSmokeTest: Tests run: 2, Failures: 0, Errors: 0, Skipped: 0
WARNING: Unsupported JavaFX configuration: classes were loaded from 'unnamed module @7e0e6aa2'
```

Combined result:

```text
Tests run: 15, Failures: 0, Errors: 0, Skipped: 5
```

`mvn clean package` finished at 23:48 Europe/Kyiv (`2026-11-30T21:48:54Z`) with `BUILD SUCCESS` in 1.955 seconds. It repeated the same 15 tests, with the same 5 skips, and wrote `target/balletflow-0.1.0-SNAPSHOT.jar`.

`mvn -q javafx:run` opened a window titled `BalletFlow` at 840 by 520. The quiet flag hid the Maven summary, so a `BUILD SUCCESS` line was not captured for this launch. The window closed and the shell returned.

VS Code was not opened in this environment. Its diagnostics are not claimed here.

## Original SQL checksums

Before and after this stage:

```text
7faf860798449e1dfff53447f660e662803f1b9f584369a28ba0de817e394a0e  database/original/my_project.sql
8c9c04b690f5b4a0fe353d0fc135f1946f35925ceaeab4bb66236dd84f287d88  database/original/queries.sql
```

The files were not modified and were not executed.

## Known limitations

- MySQL is not available in this environment, so the live schema check and the five integration tests are not passed.
- The JavaFX unnamed-module warning still appears during `mvn test`.
- The welcome window does not call the database.
- There is no connection pool and no `PreparedStatement` for school records.
- Re-running the schema scripts does not migrate a table that was created with an older shape. It only skips existing tables.

## Blockers

- Installing or reaching MySQL was not possible here. The integration tests are skipped, not passed.
- `gh auth status` reports the account `cursor`. The push uses the environment integration token, not a personal login verified as `IG1234567`.

## Git identity

Checked on 30 November 2026. No token is recorded.

| Check | Result |
| --- | --- |
| Branch | `main` |
| Parent commit | `0ea0359`, `Stage 1 Project Foundation` |
| Commit message | `Stage 2 Database Integration` |
| Author and committer | `IG1234567 <126507009+IG1234567@users.noreply.github.com>`, the same identity as the Stage 1 commit |
| `gh auth status` | Active account `cursor` |
| Push credential | The Git remote uses a GitHub integration token. `GET /user` returns `Resource not accessible by integration`. This is not a verified `gh` login as `IG1234567`. |

The commit is not signed with the environment signing key. `gh auth status` still reports `cursor`.

## Acceptance

| Criterion | Status |
| --- | --- |
| Stage 01 smoke tests | PASS |
| Configuration unit tests | PASS |
| JDBC dependency resolves | PASS |
| Package build | PASS |
| Welcome window opens | PASS |
| Original SQL checksums | PASS |
| Schema scripts created | PASS |
| Live schema verification | BLOCKED |
| Integration tests | SKIPPED |
| VS Code dependency check | PENDING |
| Commit on `main` as `IG1234567` | This commit. The author email matches `0ea0359`. `gh` still reports `cursor`. |
| Push | Requested to `origin main` with the environment integration token. |
| Stage 03 work | Not started |

## Review corrections

These corrections were reviewed on 1 December 2026, 00:03 Europe/Kyiv. The earlier sections record the first implementation. They are kept as history.

- `database/README.md` no longer passes `--database=balletflow` to the script that creates the database. MySQL Workbench steps for Windows are included. All five scripts are listed in order.
- Seed scripts no longer use `INSERT IGNORE`. A missing primary key is inserted. An existing primary key is not updated. `INSERT IGNORE` can turn a bad value into a warning, so a hidden warning is not treated as validation.
- Emma Williams is inserted with ballet level 2. Payments 1, 2, and 3 are inserted with the audit note `Verified receipt`. The trailing `UPDATE` statements were removed so a second run cannot overwrite later records.
- The claim that `CLASS` is a MySQL 8 reserved word was wrong. The table name and the quotes remain. The explanation was corrected.
- The demonstration addresses are `anna@example.com` and the `balletschool.example` addresses. The old "example.com addresses" wording was too narrow.
- `verify-schema.sql` now checks the 15 tables, 16 foreign keys, primary keys, the attendance key, unique constraints, the payment check, duplicate emails, negative amounts, class times, orphan rows, row counts, and the selected database.
- The expected fresh-database counts are documented in `database/README.md`. They are expected values. They were not executed here.
- `AGENTS.md` now requires `main` only: no branches, no pull requests, one commit per stage, and no rewrite without explicit approval.

## Review test results

`mvn clean test` finished at 00:03 Europe/Kyiv on 1 December 2026. Maven recorded `Finished at: 2026-11-30T22:03:20Z`.

```text
DatabaseConfigTest: Tests run: 8, Failures: 0, Errors: 0, Skipped: 0
DatabaseIntegrationTest: Tests run: 5, Failures: 0, Errors: 0, Skipped: 5
BalletFlowApplicationSmokeTest: Tests run: 2, Failures: 0, Errors: 0, Skipped: 0
Tests run: 15, Failures: 0, Errors: 0, Skipped: 5
BUILD SUCCESS
Total time: 1.857 s
```

The five skipped tests are the MySQL integration tests. MySQL is not installed in this environment. They are not passed tests.

`mvn clean package` finished at 00:03 Europe/Kyiv (`2026-11-30T22:03:25Z`) with `BUILD SUCCESS` in 1.929 seconds. It repeated the same 15 tests and the same 5 skips, and wrote `target/balletflow-0.1.0-SNAPSHOT.jar`.

The JavaFX Windows profiles in `pom.xml`, including `javafx-windows-aarch64`, were not changed.

`mvn -q javafx:run` opened a window titled `BalletFlow` at 840 by 520. The quiet flag hid the Maven summary. The window was closed and the shell returned.

`verify-schema.sql` was not executed. There is no actual MySQL result to report.

Original SQL checksums after the review, unchanged from before the review:

```text
7faf860798449e1dfff53447f660e662803f1b9f584369a28ba0de817e394a0e  database/original/my_project.sql
8c9c04b690f5b4a0fe353d0fc135f1946f35925ceaeab4bb66236dd84f287d88  database/original/queries.sql
```

## Review Git status

The owner asked to put these corrections into the existing Stage 2 commit and push `main`. That replaces `0d41fcc` and keeps the parent `0ea0359`. The message stays `Stage 2 Database Integration`. There is no second Stage 2 commit and no co-author trailer.

`gh auth status` in this environment still reports `cursor`. The commit author and committer stay `IG1234567 <126507009+IG1234567@users.noreply.github.com>`, which is the identity already on `0d41fcc`. The push uses the environment integration token. This report does not treat that token as a verified `gh` login for `IG1234567`.

Stage 02 is not approved. Local MySQL validation is still outstanding.

## Stop

Stage 03 has not been started. There is no student screen, repository, payment feature, attendance feature, dashboard, login, or GitHub Pages site. Wait for the owner's local validation and explicit approval.
