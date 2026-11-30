# BalletFlow database

Stage 02 adds an application database named `balletflow`. The original university files in `database/original/` are not executed and must not be edited.

The assignment script creates a database named `my_project_check`. It does not create a database named `ballet_school`. Do not drop or modify `ballet_school` if that database already exists on a machine. BalletFlow uses `balletflow` and copies only the final table shape.

## Execution order

Run these five scripts in this order:

1. `schema/01-create-database.sql` — creates `balletflow` if it is missing. It does not select a database.
2. `schema/02-create-tables.sql` — creates the 15 tables.
3. `schema/03-seed-reference-data.sql` — inserts lookup rows that are not already present.
4. `schema/04-seed-demo-data.sql` — inserts fictional demonstration rows that are not already present.
5. `verification/verify-schema.sql` — reads the schema and the row counts. It does not change data.

None of these scripts contains `DROP DATABASE`.

## Command line

The first command must not name `balletflow` as the current database. That database does not exist yet.

`--show-warnings` prints server warnings. A warning is not a successful validation. After the five scripts, compare `verify-schema.sql` with the expected table below.

```bash
mysql --host=localhost --port=3306 --user="$DB_USER" --password --show-warnings < database/schema/01-create-database.sql
mysql --host=localhost --port=3306 --user="$DB_USER" --password --show-warnings < database/schema/02-create-tables.sql
mysql --host=localhost --port=3306 --user="$DB_USER" --password --show-warnings < database/schema/03-seed-reference-data.sql
mysql --host=localhost --port=3306 --user="$DB_USER" --password --show-warnings < database/schema/04-seed-demo-data.sql
mysql --host=localhost --port=3306 --user="$DB_USER" --password --show-warnings < database/verification/verify-schema.sql
```

On Windows Command Prompt the same order uses backslashes and `%DB_USER%`:

```cmd
mysql --host=localhost --port=3306 --user=%DB_USER% --password --show-warnings < database\schema\01-create-database.sql
mysql --host=localhost --port=3306 --user=%DB_USER% --password --show-warnings < database\schema\02-create-tables.sql
mysql --host=localhost --port=3306 --user=%DB_USER% --password --show-warnings < database\schema\03-seed-reference-data.sql
mysql --host=localhost --port=3306 --user=%DB_USER% --password --show-warnings < database\schema\04-seed-demo-data.sql
mysql --host=localhost --port=3306 --user=%DB_USER% --password --show-warnings < database\verification\verify-schema.sql
```

## MySQL Workbench on Windows

1. Open MySQL Workbench and connect to the local MySQL 8 server.
2. Leave the schema list alone. Do not set the default schema to `balletflow` before the first script, because that schema is created by the script.
3. Choose File, Open SQL Script, and open `database/schema/01-create-database.sql`.
4. Click the lightning bolt, Execute. The Action Output must not show an error. If a warning appears, read it. A warning is not validation.
5. Repeat File, Open SQL Script for the remaining files, one at a time, in the order listed above. Execute each file before opening the next one.
6. Do not open `database/original/my_project.sql` or `database/original/queries.sql`.
7. Do not drop `ballet_school` or any other existing database.
8. The last script is the check. Compare its result grid with the expected values below. Those values are the specification for a fresh database. They are not a record of a run in this repository.

## Seed behavior

The seed scripts insert a row only when its primary key is absent. They do not update a row that is already there. Running them again does not replace demonstration data that the application has changed.

`INSERT IGNORE` is not used. That statement can convert a duplicate key, a truncated value, or another data problem into a warning. If the client hides warnings, the script looks successful. A real constraint error in these scripts stops the statement. The verification script is the check. The seed scripts are not the check.

Emma Williams is inserted with `level_id` 2. Payments 1, 2, and 3 are inserted with `audit_note` set to `Verified receipt`. Those values used to be applied by `UPDATE` after the insert. The updates were removed so a second run cannot overwrite a later change.

## Expected result on a fresh database

This table is the expected result. It was not produced by executing the scripts in the Stage 02 environment, because MySQL was not available there.

| Check | Expected |
| --- | --- |
| Selected database | `balletflow` |
| Tables | 15, and no missing or unexpected table |
| Foreign keys | 16 |
| Attendance primary key | `student_id`, `class_id` |
| Unique constraints | Student email, teacher email, and the lookup names and level order |
| Check constraint | `chk_payment_amount` |
| Duplicate student emails | 0 |
| Duplicate non-null teacher emails | 0 |
| Negative payments | 0 |
| Class rows with `ends_at` earlier than or equal to `starts_at` | 0 |
| Orphan attendance, payment, and preparation rows | 0 |
| `student_status` | 4 |
| `ballet_level` | 4 |
| `class_type` | 5 |
| `payment_type` | 6 |
| `payment_status` | 5 |
| `target_type` | 3 |
| `preparation_status` | 5 |
| Teachers | 10 |
| Studios | 5 |
| Students | 21 |
| Classes | 20 |
| Attendance records | 30 |
| Payments | 20 |
| Ballet scenes | 10 |
| Preparations | 20 |
| Rows in all 15 tables | 168 |
| Payments with an audit note | 3 |

Reference rows are 32. Demonstration rows are 136. The total is 168.

## What is not in these scripts

- No change to `database/original/my_project.sql` or `database/original/queries.sql`.
- No `DROP DATABASE`.
- No connection password.

The table name `class` is kept and quoted. `CLASS` is not a reserved word in MySQL 8. The quotes do not change the table name.
