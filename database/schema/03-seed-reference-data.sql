-- Reference rows used by foreign keys.
-- These names come from the original assignment. They are lookup values, not personal records.
--
-- Missing primary keys are inserted. An existing primary key is left unchanged.
-- This script does not use INSERT IGNORE. INSERT IGNORE can turn a data error into a
-- warning, and a client that hides warnings can treat that warning as success.
-- A constraint error in this script stops the statement.

USE balletflow;

INSERT INTO student_status (status_id, status_name)
SELECT seed.status_id, seed.status_name
FROM (
    SELECT 1 AS status_id, 'ACTIVE' AS status_name
    UNION ALL SELECT 2, 'PAUSED'
    UNION ALL SELECT 3, 'GRADUATED'
    UNION ALL SELECT 4, 'LEFT'
) AS seed
LEFT JOIN student_status AS existing ON existing.status_id = seed.status_id
WHERE existing.status_id IS NULL;

INSERT INTO ballet_level (level_id, level_name, level_order)
SELECT seed.level_id, seed.level_name, seed.level_order
FROM (
    SELECT 1 AS level_id, 'Beginner' AS level_name, 1 AS level_order
    UNION ALL SELECT 2, 'Intermediate', 2
    UNION ALL SELECT 3, 'Advanced', 3
    UNION ALL SELECT 4, 'Pre-Professional', 4
) AS seed
LEFT JOIN ballet_level AS existing ON existing.level_id = seed.level_id
WHERE existing.level_id IS NULL;

INSERT INTO class_type (class_type_id, type_name)
SELECT seed.class_type_id, seed.type_name
FROM (
    SELECT 1 AS class_type_id, 'Ballet Technique' AS type_name
    UNION ALL SELECT 2, 'Pointe'
    UNION ALL SELECT 3, 'Repertoire'
    UNION ALL SELECT 4, 'Contemporary'
    UNION ALL SELECT 5, 'Private Lesson'
) AS seed
LEFT JOIN class_type AS existing ON existing.class_type_id = seed.class_type_id
WHERE existing.class_type_id IS NULL;

INSERT INTO payment_type (payment_type_id, type_name)
SELECT seed.payment_type_id, seed.type_name
FROM (
    SELECT 1 AS payment_type_id, 'MEMBERSHIP_FEE' AS type_name
    UNION ALL SELECT 2, 'PRIVATE_LESSON'
    UNION ALL SELECT 3, 'CLASS_PACKAGE'
    UNION ALL SELECT 4, 'COSTUME'
    UNION ALL SELECT 5, 'COMPETITION_FEE'
    UNION ALL SELECT 6, 'OTHER'
) AS seed
LEFT JOIN payment_type AS existing ON existing.payment_type_id = seed.payment_type_id
WHERE existing.payment_type_id IS NULL;

INSERT INTO payment_status (status_id, status_name)
SELECT seed.status_id, seed.status_name
FROM (
    SELECT 1 AS status_id, 'PENDING' AS status_name
    UNION ALL SELECT 2, 'PAID'
    UNION ALL SELECT 3, 'PARTIALLY_PAID'
    UNION ALL SELECT 4, 'CANCELLED'
    UNION ALL SELECT 5, 'REFUNDED'
) AS seed
LEFT JOIN payment_status AS existing ON existing.status_id = seed.status_id
WHERE existing.status_id IS NULL;

INSERT INTO target_type (target_type_id, type_name)
SELECT seed.target_type_id, seed.type_name
FROM (
    SELECT 1 AS target_type_id, 'PERFORMANCE' AS type_name
    UNION ALL SELECT 2, 'COMPETITION'
    UNION ALL SELECT 3, 'AUDITION'
) AS seed
LEFT JOIN target_type AS existing ON existing.target_type_id = seed.target_type_id
WHERE existing.target_type_id IS NULL;

INSERT INTO preparation_status (status_id, status_name)
SELECT seed.status_id, seed.status_name
FROM (
    SELECT 1 AS status_id, 'PLANNED' AS status_name
    UNION ALL SELECT 2, 'IN_PROGRESS'
    UNION ALL SELECT 3, 'READY'
    UNION ALL SELECT 4, 'COMPLETED'
    UNION ALL SELECT 5, 'CANCELLED'
) AS seed
LEFT JOIN preparation_status AS existing ON existing.status_id = seed.status_id
WHERE existing.status_id IS NULL;
