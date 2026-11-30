# Database design

Stage 02 reads the final shape of `database/original/my_project.sql`. The assignment builds that shape by creating tables and then altering them. The application scripts in `database/schema/` create the final shape directly in a separate database named `balletflow`.

The assignment file creates `my_project_check`. It does not mention a database named `ballet_school`. BalletFlow does not execute the assignment file and does not drop any existing database.

All 15 expected tables are present:

`student`, `teacher`, `studio`, `class`, `attendance`, `student_status`, `ballet_level`, `class_type`, `payment_type`, `payment_status`, `payment`, `ballet_scene`, `target_type`, `preparation_status`, `preparation`.

## Tables

| Table | Purpose | Primary key | Required relationships |
| --- | --- | --- | --- |
| `student_status` | Lookup of enrollment states | `status_id` | None |
| `ballet_level` | Ordered skill levels | `level_id` | None |
| `teacher` | People who teach classes and coach preparations | `teacher_id` | None |
| `studio` | Rooms where classes meet | `studio_id` | None |
| `class_type` | Kind of class, such as pointe or repertoire | `class_type_id` | None |
| `student` | People enrolled at the school | `student_id` | `status_id` to `student_status`; optional `level_id` to `ballet_level` |
| `class` | A scheduled lesson | `class_id` | `teacher_id`, `studio_id`; optional `class_type_id` and `level_id` |
| `attendance` | Whether one student attended one class | (`student_id`, `class_id`) | Both columns are required |
| `payment_type` | Kind of charge | `payment_type_id` | None |
| `payment_status` | State of a charge | `status_id` | None |
| `payment` | Money recorded for one student | `payment_id` | `student_id`, `payment_type_id`, `status_id` |
| `ballet_scene` | A piece being prepared | `ballet_scene_id` | None |
| `target_type` | Why a scene is prepared | `target_type_id` | None |
| `preparation_status` | How far a preparation has progressed | `status_id` | None |
| `preparation` | One student's work on one scene | `preparation_id` | Student, teacher, scene, target type, and status |

## Important columns and constraints

`student.email` is `VARCHAR(120) NOT NULL UNIQUE`. `student.enrollment_date` is `DATE NOT NULL` and defaults to the current date. `student.date_of_birth` is nullable. The earlier `age` column and its check constraint are removed by the assignment, so they are not part of the application schema. `student.status_id` defaults to `1`.

`teacher.email` is `VARCHAR(120)` and unique, and it may be null. `studio.name` is required. `class.name`, `teacher_id`, `studio_id`, and `starts_at` are required. `class.class_type_id`, `level_id`, and `ends_at` may be null. The application scripts quote `class`. `CLASS` is not a reserved word in MySQL 8. The quotes keep the assignment name explicit.

`attendance.attended` is `BOOLEAN NOT NULL`. Deleting a student or a class cascades to attendance. Other foreign keys use `ON DELETE RESTRICT`.

`payment.amount` is `DECIMAL(10,2) NOT NULL` and must be zero or greater. `payment.currency` is `CHAR(3) NOT NULL` and defaults to `EUR`. `payment.audit_note` is the nullable column added at the end of the assignment. Dates on a payment may be null.

`preparation.target_date` is required. `preparation.notes` may be null. `preparation.status_id` defaults to `1`.

Lookup names are unique: status names, level names, level order, class types, payment types, payment statuses, target types, and preparation statuses.

## Cardinality

- One student status is used by many students. Every student has one status.
- One ballet level is used by many students and many classes. A student or a class may have no level.
- One teacher teaches many classes and coaches many preparations.
- One studio hosts many classes. Every class has one studio and one teacher.
- One class type describes many classes. A class may have no type.
- One student has many attendance rows and many payments. One class has many attendance rows.
- One payment has one student, one payment type, and one payment status.
- One preparation has one student, one teacher, one scene, one target type, and one preparation status.

## Business rules taken from the schema

- A student email cannot be repeated.
- A class cannot be stored without a teacher, a studio, and a start time.
- Attendance is one row per student and class, not a list of duplicate visits.
- A payment amount cannot be negative.
- Money uses `DECIMAL`, not a floating-point type.
- Class times use `DATETIME`. Enrollment, birth, payment, and target dates use `DATE`.
- Reference rows are inserted before the people, classes, payments, and preparations that point at them.

## ER diagram

```mermaid
erDiagram
    student_status ||--o{ student : status
    ballet_level |o--o{ student : level
    ballet_level |o--o{ class_session : level
    teacher ||--o{ class_session : teaches
    studio ||--o{ class_session : hosts
    class_type |o--o{ class_session : type
    student ||--o{ attendance : attends
    class_session ||--o{ attendance : session
    student ||--o{ payment : pays
    payment_type ||--o{ payment : type
    payment_status ||--o{ payment : status
    student ||--o{ preparation : prepares
    teacher ||--o{ preparation : coaches
    ballet_scene ||--o{ preparation : scene
    target_type ||--o{ preparation : target
    preparation_status ||--o{ preparation : status
```

The diagram labels the class table `class_session` so the picture stays easy to read. The SQL table name remains `class`.

## Not changed in Stage 02

The application scripts do not rename `class`, do not add new columns, and do not drop the assignment's `audit_note` column. Those would be schema changes and need a separate decision.
