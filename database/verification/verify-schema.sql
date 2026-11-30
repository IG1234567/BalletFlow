-- Read-only checks for the balletflow database.
-- This script does not insert, update, or delete rows.
-- Compare the result with the expected fresh-database values in database/README.md.
-- An empty problem list or a zero count is the expected shape. These queries do not
-- decide pass or fail by themselves.

USE balletflow;

SELECT DATABASE() AS selected_database;

SELECT COUNT(*) AS table_count
FROM information_schema.tables
WHERE table_schema = 'balletflow'
  AND table_type = 'BASE TABLE';

SELECT expected.table_name AS missing_table
FROM (
    SELECT 'attendance' AS table_name
    UNION ALL SELECT 'ballet_level'
    UNION ALL SELECT 'ballet_scene'
    UNION ALL SELECT 'class'
    UNION ALL SELECT 'class_type'
    UNION ALL SELECT 'payment'
    UNION ALL SELECT 'payment_status'
    UNION ALL SELECT 'payment_type'
    UNION ALL SELECT 'preparation'
    UNION ALL SELECT 'preparation_status'
    UNION ALL SELECT 'student'
    UNION ALL SELECT 'student_status'
    UNION ALL SELECT 'studio'
    UNION ALL SELECT 'target_type'
    UNION ALL SELECT 'teacher'
) AS expected
LEFT JOIN information_schema.tables AS actual
    ON actual.table_schema = 'balletflow'
   AND actual.table_name = expected.table_name
   AND actual.table_type = 'BASE TABLE'
WHERE actual.table_name IS NULL
ORDER BY expected.table_name;

SELECT table_name AS unexpected_table
FROM information_schema.tables
WHERE table_schema = 'balletflow'
  AND table_type = 'BASE TABLE'
  AND table_name NOT IN (
      'attendance', 'ballet_level', 'ballet_scene', 'class', 'class_type',
      'payment', 'payment_status', 'payment_type', 'preparation', 'preparation_status',
      'student', 'student_status', 'studio', 'target_type', 'teacher'
  )
ORDER BY table_name;

SELECT table_name, column_name, ordinal_position
FROM information_schema.key_column_usage
WHERE table_schema = 'balletflow'
  AND constraint_name = 'PRIMARY'
ORDER BY table_name, ordinal_position;

SELECT COUNT(*) AS attendance_primary_key_columns
FROM information_schema.key_column_usage
WHERE table_schema = 'balletflow'
  AND table_name = 'attendance'
  AND constraint_name = 'PRIMARY'
  AND column_name IN ('student_id', 'class_id');

SELECT COUNT(*) AS foreign_key_count
FROM information_schema.referential_constraints
WHERE constraint_schema = 'balletflow';

SELECT table_name, constraint_name, column_name, referenced_table_name, referenced_column_name
FROM information_schema.key_column_usage
WHERE table_schema = 'balletflow'
  AND referenced_table_name IS NOT NULL
ORDER BY table_name, constraint_name, ordinal_position;

SELECT table_name, constraint_name
FROM information_schema.table_constraints
WHERE table_schema = 'balletflow'
  AND constraint_type = 'UNIQUE'
ORDER BY table_name, constraint_name;

SELECT table_name, constraint_name, check_clause
FROM information_schema.check_constraints
WHERE constraint_schema = 'balletflow'
ORDER BY table_name, constraint_name;

SELECT COUNT(*) AS duplicate_student_email_groups
FROM (
    SELECT email
    FROM student
    GROUP BY email
    HAVING COUNT(*) > 1
) AS duplicates;

SELECT COUNT(*) AS duplicate_teacher_email_groups
FROM (
    SELECT email
    FROM teacher
    WHERE email IS NOT NULL
    GROUP BY email
    HAVING COUNT(*) > 1
) AS duplicates;

SELECT COUNT(*) AS negative_payments
FROM payment
WHERE amount < 0;

SELECT COUNT(*) AS invalid_class_times
FROM `class`
WHERE ends_at IS NOT NULL
  AND ends_at <= starts_at;

SELECT COUNT(*) AS orphan_attendance
FROM attendance
LEFT JOIN student ON student.student_id = attendance.student_id
LEFT JOIN `class` ON `class`.class_id = attendance.class_id
WHERE student.student_id IS NULL
   OR `class`.class_id IS NULL;

SELECT COUNT(*) AS orphan_payments
FROM payment
LEFT JOIN student ON student.student_id = payment.student_id
LEFT JOIN payment_type ON payment_type.payment_type_id = payment.payment_type_id
LEFT JOIN payment_status ON payment_status.status_id = payment.status_id
WHERE student.student_id IS NULL
   OR payment_type.payment_type_id IS NULL
   OR payment_status.status_id IS NULL;

SELECT COUNT(*) AS orphan_preparations
FROM preparation
LEFT JOIN student ON student.student_id = preparation.student_id
LEFT JOIN teacher ON teacher.teacher_id = preparation.teacher_id
LEFT JOIN ballet_scene ON ballet_scene.ballet_scene_id = preparation.ballet_scene_id
LEFT JOIN target_type ON target_type.target_type_id = preparation.target_type_id
LEFT JOIN preparation_status ON preparation_status.status_id = preparation.status_id
WHERE student.student_id IS NULL
   OR teacher.teacher_id IS NULL
   OR ballet_scene.ballet_scene_id IS NULL
   OR target_type.target_type_id IS NULL
   OR preparation_status.status_id IS NULL;

SELECT 'student_status' AS table_name, COUNT(*) AS row_count FROM student_status
UNION ALL SELECT 'ballet_level', COUNT(*) FROM ballet_level
UNION ALL SELECT 'teacher', COUNT(*) FROM teacher
UNION ALL SELECT 'studio', COUNT(*) FROM studio
UNION ALL SELECT 'class_type', COUNT(*) FROM class_type
UNION ALL SELECT 'student', COUNT(*) FROM student
UNION ALL SELECT 'class', COUNT(*) FROM `class`
UNION ALL SELECT 'attendance', COUNT(*) FROM attendance
UNION ALL SELECT 'payment_type', COUNT(*) FROM payment_type
UNION ALL SELECT 'payment_status', COUNT(*) FROM payment_status
UNION ALL SELECT 'payment', COUNT(*) FROM payment
UNION ALL SELECT 'ballet_scene', COUNT(*) FROM ballet_scene
UNION ALL SELECT 'target_type', COUNT(*) FROM target_type
UNION ALL SELECT 'preparation_status', COUNT(*) FROM preparation_status
UNION ALL SELECT 'preparation', COUNT(*) FROM preparation
ORDER BY table_name;

SELECT SUM(row_count) AS total_rows
FROM (
    SELECT COUNT(*) AS row_count FROM student_status
    UNION ALL SELECT COUNT(*) FROM ballet_level
    UNION ALL SELECT COUNT(*) FROM teacher
    UNION ALL SELECT COUNT(*) FROM studio
    UNION ALL SELECT COUNT(*) FROM class_type
    UNION ALL SELECT COUNT(*) FROM student
    UNION ALL SELECT COUNT(*) FROM `class`
    UNION ALL SELECT COUNT(*) FROM attendance
    UNION ALL SELECT COUNT(*) FROM payment_type
    UNION ALL SELECT COUNT(*) FROM payment_status
    UNION ALL SELECT COUNT(*) FROM payment
    UNION ALL SELECT COUNT(*) FROM ballet_scene
    UNION ALL SELECT COUNT(*) FROM target_type
    UNION ALL SELECT COUNT(*) FROM preparation_status
    UNION ALL SELECT COUNT(*) FROM preparation
) AS counts;

SELECT COUNT(*) AS payments_with_audit_note
FROM payment
WHERE audit_note IS NOT NULL;
