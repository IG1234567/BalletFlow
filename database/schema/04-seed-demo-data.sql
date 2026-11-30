-- Fictional demonstration rows.
-- One address uses example.com: anna@example.com.
-- The other addresses use balletschool.example.
-- These are sample names, not a real school roster.
--
-- Missing primary keys are inserted. An existing primary key is left unchanged,
-- so running this script again does not overwrite application records.
-- This script does not use INSERT IGNORE and does not contain UPDATE.
-- A constraint error stops the statement. A warning is not validation.
-- Compare the database with database/verification/verify-schema.sql.

USE balletflow;

INSERT INTO teacher (teacher_id, name, email)
SELECT seed.teacher_id, seed.name, seed.email
FROM (
    SELECT 1 AS teacher_id, 'Elena Petrova' AS name, 'elena.petrova@balletschool.example' AS email
    UNION ALL SELECT 2, 'Marco Bellini', 'marco.bellini@balletschool.example'
    UNION ALL SELECT 3, 'Sofia Laurent', 'sofia.laurent@balletschool.example'
    UNION ALL SELECT 4, 'Daniel Kim', 'daniel.kim@balletschool.example'
    UNION ALL SELECT 5, 'Isabella Rossi', 'isabella.rossi@balletschool.example'
    UNION ALL SELECT 6, 'Nina Volkov', 'nina.volkov@balletschool.example'
    UNION ALL SELECT 7, 'Oliver Grant', 'oliver.grant@balletschool.example'
    UNION ALL SELECT 8, 'Camila Duarte', 'camila.duarte@balletschool.example'
    UNION ALL SELECT 9, 'Julien Moreau', 'julien.moreau@balletschool.example'
    UNION ALL SELECT 10, 'Maya Chen', 'maya.chen@balletschool.example'
) AS seed
LEFT JOIN teacher AS existing ON existing.teacher_id = seed.teacher_id
WHERE existing.teacher_id IS NULL;

INSERT INTO studio (studio_id, name)
SELECT seed.studio_id, seed.name
FROM (
    SELECT 1 AS studio_id, 'Grand Studio' AS name
    UNION ALL SELECT 2, 'Mirror Hall'
    UNION ALL SELECT 3, 'Pointe Room'
    UNION ALL SELECT 4, 'Black Box Theatre'
    UNION ALL SELECT 5, 'Private Coaching Studio'
) AS seed
LEFT JOIN studio AS existing ON existing.studio_id = seed.studio_id
WHERE existing.studio_id IS NULL;

INSERT INTO student (
    student_id, name, email, enrollment_date, date_of_birth, status_id, level_id
)
SELECT seed.student_id, seed.name, seed.email, seed.enrollment_date,
       seed.date_of_birth, seed.status_id, seed.level_id
FROM (
    SELECT 1 AS student_id, 'Anna Smith' AS name, 'anna@example.com' AS email,
           DATE '2026-10-28' AS enrollment_date, DATE '2010-06-18' AS date_of_birth,
           1 AS status_id, 3 AS level_id
    UNION ALL SELECT 2, 'Emma Williams', 'emma.williams@balletschool.example', '2026-09-03', '2011-04-12', 1, 2
    UNION ALL SELECT 3, 'Lukas Novak', 'lukas.novak@balletschool.example', '2026-09-04', '2009-11-03', 1, 3
    UNION ALL SELECT 4, 'Mia Garcia', 'mia.garcia@balletschool.example', '2026-09-05', '2012-07-21', 1, 2
    UNION ALL SELECT 5, 'Noah Brown', 'noah.brown@balletschool.example', '2026-09-06', '2010-02-18', 1, 2
    UNION ALL SELECT 6, 'Sophie Martin', 'sophie.martin@balletschool.example', '2026-09-07', '2008-09-09', 1, 4
    UNION ALL SELECT 7, 'Olivia Taylor', 'olivia.taylor@balletschool.example', '2026-09-08', '2013-01-25', 1, 1
    UNION ALL SELECT 8, 'Leo Fischer', 'leo.fischer@balletschool.example', '2026-09-09', '2011-12-02', 1, 2
    UNION ALL SELECT 9, 'Amelia Clark', 'amelia.clark@balletschool.example', '2026-09-10', '2009-05-30', 1, 3
    UNION ALL SELECT 10, 'Eva Nowak', 'eva.nowak@balletschool.example', '2026-09-11', '2010-08-14', 1, 3
    UNION ALL SELECT 11, 'Hugo Silva', 'hugo.silva@balletschool.example', '2026-09-12', '2012-03-06', 1, 1
    UNION ALL SELECT 12, 'Charlotte Lee', 'charlotte.lee@balletschool.example', '2026-09-13', '2007-10-19', 1, 4
    UNION ALL SELECT 13, 'Gabriel Costa', 'gabriel.costa@balletschool.example', '2026-09-14', '2009-06-11', 1, 3
    UNION ALL SELECT 14, 'Zoe Anderson', 'zoe.anderson@balletschool.example', '2026-09-15', '2013-04-08', 1, 1
    UNION ALL SELECT 15, 'Alice Dubois', 'alice.dubois@balletschool.example', '2026-09-16', '2011-09-27', 2, 2
    UNION ALL SELECT 16, 'Maxim Ivanov', 'maxim.ivanov@balletschool.example', '2026-09-17', '2008-12-15', 1, 4
    UNION ALL SELECT 17, 'Clara Jensen', 'clara.jensen@balletschool.example', '2026-09-18', '2010-01-04', 1, 3
    UNION ALL SELECT 18, 'Ethan Wilson', 'ethan.wilson@balletschool.example', '2026-09-19', '2012-10-23', 1, 2
    UNION ALL SELECT 19, 'Lily Evans', 'lily.evans@balletschool.example', '2026-09-20', '2009-03-17', 1, 3
    UNION ALL SELECT 20, 'Theo Bernard', 'theo.bernard@balletschool.example', '2026-09-01', '2011-06-05', 1, 2
    UNION ALL SELECT 21, 'Grace Murphy', 'grace.murphy@balletschool.example', '2026-09-02', '2008-07-28', 3, 4
) AS seed
LEFT JOIN student AS existing ON existing.student_id = seed.student_id
WHERE existing.student_id IS NULL;

INSERT INTO `class` (
    class_id, name, teacher_id, studio_id, starts_at, class_type_id, level_id, ends_at
)
SELECT seed.class_id, seed.name, seed.teacher_id, seed.studio_id, seed.starts_at,
       seed.class_type_id, seed.level_id, seed.ends_at
FROM (
    SELECT 1 AS class_id, 'Beginner Ballet A' AS name, 1 AS teacher_id, 1 AS studio_id,
           TIMESTAMP '2026-11-02 16:00:00' AS starts_at, 1 AS class_type_id, 1 AS level_id,
           TIMESTAMP '2026-11-02 17:00:00' AS ends_at
    UNION ALL SELECT 2, 'Beginner Ballet B', 2, 2, '2026-11-02 17:00:00', 1, 1, '2026-11-02 18:00:00'
    UNION ALL SELECT 3, 'Intermediate Technique A', 3, 3, '2026-11-02 18:00:00', 1, 2, '2026-11-02 19:00:00'
    UNION ALL SELECT 4, 'Intermediate Technique B', 4, 4, '2026-11-02 19:00:00', 1, 2, '2026-11-02 20:00:00'
    UNION ALL SELECT 5, 'Advanced Ballet Technique', 5, 5, '2026-11-03 16:00:00', 1, 3, '2026-11-03 17:00:00'
    UNION ALL SELECT 6, 'Pre-Professional Technique', 6, 1, '2026-11-03 17:00:00', 1, 4, '2026-11-03 18:00:00'
    UNION ALL SELECT 7, 'Pointe Foundations', 7, 2, '2026-11-03 18:00:00', 2, 2, '2026-11-03 19:00:00'
    UNION ALL SELECT 8, 'Pointe Intermediate', 8, 3, '2026-11-03 19:00:00', 2, 3, '2026-11-03 20:00:00'
    UNION ALL SELECT 9, 'Pointe Advanced', 9, 4, '2026-11-04 16:00:00', 2, 4, '2026-11-04 17:00:00'
    UNION ALL SELECT 10, 'Repertoire: Swan Lake', 10, 5, '2026-11-04 17:00:00', 3, 3, '2026-11-04 18:00:00'
    UNION ALL SELECT 11, 'Repertoire: Giselle', 1, 1, '2026-11-04 18:00:00', 3, 4, '2026-11-04 19:00:00'
    UNION ALL SELECT 12, 'Repertoire: Nutcracker', 2, 2, '2026-11-04 19:00:00', 3, 2, '2026-11-04 20:00:00'
    UNION ALL SELECT 13, 'Contemporary Foundations', 3, 3, '2026-11-05 16:00:00', 4, 1, '2026-11-05 17:00:00'
    UNION ALL SELECT 14, 'Contemporary Intermediate', 4, 4, '2026-11-05 17:00:00', 4, 2, '2026-11-05 18:00:00'
    UNION ALL SELECT 15, 'Contemporary Advanced', 5, 5, '2026-11-05 18:00:00', 4, 3, '2026-11-05 19:00:00'
    UNION ALL SELECT 16, 'Private Coaching: Anna', 6, 1, '2026-11-05 19:00:00', 5, 3, '2026-11-05 20:00:00'
    UNION ALL SELECT 17, 'Private Coaching: Sophie', 7, 2, '2026-11-06 16:00:00', 5, 4, '2026-11-06 17:00:00'
    UNION ALL SELECT 18, 'Private Coaching: Maxim', 8, 3, '2026-11-06 17:00:00', 5, 4, '2026-11-06 18:00:00'
    UNION ALL SELECT 19, 'Competition Rehearsal', 9, 4, '2026-11-06 18:00:00', 3, 4, '2026-11-06 19:00:00'
    UNION ALL SELECT 20, 'Stage Performance Rehearsal', 10, 5, '2026-11-06 19:00:00', 3, 3, '2026-11-06 20:00:00'
) AS seed
LEFT JOIN `class` AS existing ON existing.class_id = seed.class_id
WHERE existing.class_id IS NULL;

INSERT INTO attendance (student_id, class_id, attended)
SELECT seed.student_id, seed.class_id, seed.attended
FROM (
    SELECT 1 AS student_id, 1 AS class_id, TRUE AS attended
    UNION ALL SELECT 1, 6, TRUE
    UNION ALL SELECT 2, 2, TRUE
    UNION ALL SELECT 2, 7, TRUE
    UNION ALL SELECT 3, 3, TRUE
    UNION ALL SELECT 3, 8, TRUE
    UNION ALL SELECT 4, 4, TRUE
    UNION ALL SELECT 4, 9, FALSE
    UNION ALL SELECT 5, 5, FALSE
    UNION ALL SELECT 5, 10, TRUE
    UNION ALL SELECT 6, 6, TRUE
    UNION ALL SELECT 6, 11, TRUE
    UNION ALL SELECT 7, 7, TRUE
    UNION ALL SELECT 7, 12, TRUE
    UNION ALL SELECT 8, 8, TRUE
    UNION ALL SELECT 8, 13, FALSE
    UNION ALL SELECT 9, 9, TRUE
    UNION ALL SELECT 9, 14, TRUE
    UNION ALL SELECT 10, 10, FALSE
    UNION ALL SELECT 10, 15, TRUE
    UNION ALL SELECT 11, 11, TRUE
    UNION ALL SELECT 12, 12, TRUE
    UNION ALL SELECT 13, 13, TRUE
    UNION ALL SELECT 14, 14, TRUE
    UNION ALL SELECT 15, 15, FALSE
    UNION ALL SELECT 16, 16, TRUE
    UNION ALL SELECT 17, 17, TRUE
    UNION ALL SELECT 18, 18, TRUE
    UNION ALL SELECT 19, 19, TRUE
    UNION ALL SELECT 20, 20, FALSE
) AS seed
LEFT JOIN attendance AS existing
    ON existing.student_id = seed.student_id
   AND existing.class_id = seed.class_id
WHERE existing.student_id IS NULL;

INSERT INTO ballet_scene (ballet_scene_id, title, composer, description)
SELECT seed.ballet_scene_id, seed.title, seed.composer, seed.description
FROM (
    SELECT 1 AS ballet_scene_id, 'Swan Lake - Odette Variation' AS title,
           'Pyotr Ilyich Tchaikovsky' AS composer, 'Classical solo variation' AS description
    UNION ALL SELECT 2, 'Swan Lake - Black Swan', 'Pyotr Ilyich Tchaikovsky', 'Odile variation'
    UNION ALL SELECT 3, 'The Nutcracker - Sugar Plum Fairy', 'Pyotr Ilyich Tchaikovsky', 'Classical variation'
    UNION ALL SELECT 4, 'The Nutcracker - Waltz of the Flowers', 'Pyotr Ilyich Tchaikovsky', 'Ensemble performance'
    UNION ALL SELECT 5, 'Giselle - Act I Variation', 'Adolphe Adam', 'Romantic ballet solo'
    UNION ALL SELECT 6, 'Giselle - Peasant Pas de Deux', 'Adolphe Adam', 'Classical duet'
    UNION ALL SELECT 7, 'Don Quixote - Kitri Variation', 'Ludwig Minkus', 'Virtuoso solo'
    UNION ALL SELECT 8, 'La Bayadere - Kingdom of the Shades', 'Ludwig Minkus', 'Classical ensemble'
    UNION ALL SELECT 9, 'Sleeping Beauty - Aurora Variation', 'Pyotr Ilyich Tchaikovsky', 'Classical solo'
    UNION ALL SELECT 10, 'Coppelia - Swanilda Variation', 'Leo Delibes', 'Characterful solo'
) AS seed
LEFT JOIN ballet_scene AS existing ON existing.ballet_scene_id = seed.ballet_scene_id
WHERE existing.ballet_scene_id IS NULL;

INSERT INTO payment (
    payment_id, student_id, payment_type_id, status_id, amount, currency,
    payment_date, due_date, reference, note, audit_note
)
SELECT seed.payment_id, seed.student_id, seed.payment_type_id, seed.status_id,
       seed.amount, seed.currency, seed.payment_date, seed.due_date,
       seed.reference, seed.note, seed.audit_note
FROM (
    SELECT 1 AS payment_id, 1 AS student_id, 1 AS payment_type_id, 2 AS status_id,
           85.00 AS amount, 'EUR' AS currency, DATE '2026-10-02' AS payment_date,
           DATE '2026-11-02' AS due_date, 'BS-2026-0001' AS reference,
           'Monthly tuition' AS note, 'Verified receipt' AS audit_note
    UNION ALL SELECT 2, 2, 2, 2, 45.00, 'EUR', '2026-10-03', '2026-11-03', 'BS-2026-0002', 'One-to-one coaching', 'Verified receipt'
    UNION ALL SELECT 3, 3, 5, 1, 65.00, 'EUR', NULL, '2026-11-04', 'BS-2026-0003', 'Competition registration', 'Verified receipt'
    UNION ALL SELECT 4, 4, 4, 3, 120.00, 'EUR', '2026-10-05', '2026-11-05', 'BS-2026-0004', 'Costume contribution', NULL
    UNION ALL SELECT 5, 5, 3, 2, 160.00, 'EUR', '2026-10-06', '2026-11-06', 'BS-2026-0005', 'Five-class package', NULL
    UNION ALL SELECT 6, 6, 1, 2, 85.00, 'EUR', '2026-10-07', '2026-11-07', 'BS-2026-0006', 'Monthly tuition', NULL
    UNION ALL SELECT 7, 7, 2, 1, 45.00, 'EUR', NULL, '2026-11-08', 'BS-2026-0007', 'One-to-one coaching', NULL
    UNION ALL SELECT 8, 8, 1, 2, 85.00, 'EUR', '2026-10-09', '2026-11-09', 'BS-2026-0008', 'Monthly tuition', NULL
    UNION ALL SELECT 9, 9, 5, 4, 65.00, 'EUR', NULL, '2026-11-10', 'BS-2026-0009', 'Competition registration', NULL
    UNION ALL SELECT 10, 10, 4, 5, 120.00, 'EUR', '2026-10-11', '2026-11-11', 'BS-2026-0010', 'Costume contribution', NULL
    UNION ALL SELECT 11, 11, 1, 2, 85.00, 'EUR', '2026-10-12', '2026-11-12', 'BS-2026-0011', 'Monthly tuition', NULL
    UNION ALL SELECT 12, 12, 2, 2, 45.00, 'EUR', '2026-10-13', '2026-11-13', 'BS-2026-0012', 'One-to-one coaching', NULL
    UNION ALL SELECT 13, 13, 5, 1, 65.00, 'EUR', NULL, '2026-11-14', 'BS-2026-0013', 'Competition registration', NULL
    UNION ALL SELECT 14, 14, 4, 3, 120.00, 'EUR', '2026-10-15', '2026-11-15', 'BS-2026-0014', 'Costume contribution', NULL
    UNION ALL SELECT 15, 15, 3, 2, 160.00, 'EUR', '2026-10-16', '2026-11-16', 'BS-2026-0015', 'Five-class package', NULL
    UNION ALL SELECT 16, 16, 1, 2, 85.00, 'EUR', '2026-10-17', '2026-11-17', 'BS-2026-0016', 'Monthly tuition', NULL
    UNION ALL SELECT 17, 17, 2, 1, 45.00, 'EUR', NULL, '2026-11-18', 'BS-2026-0017', 'One-to-one coaching', NULL
    UNION ALL SELECT 18, 18, 1, 2, 85.00, 'EUR', '2026-10-19', '2026-11-19', 'BS-2026-0018', 'Monthly tuition', NULL
    UNION ALL SELECT 19, 19, 5, 4, 65.00, 'EUR', NULL, '2026-11-20', 'BS-2026-0019', 'Competition registration', NULL
    UNION ALL SELECT 20, 20, 4, 5, 120.00, 'EUR', '2026-10-21', '2026-11-01', 'BS-2026-0020', 'Costume contribution', NULL
) AS seed
LEFT JOIN payment AS existing ON existing.payment_id = seed.payment_id
WHERE existing.payment_id IS NULL;

INSERT INTO preparation (
    preparation_id, student_id, teacher_id, ballet_scene_id,
    target_type_id, target_date, status_id, notes
)
SELECT seed.preparation_id, seed.student_id, seed.teacher_id, seed.ballet_scene_id,
       seed.target_type_id, seed.target_date, seed.status_id, seed.notes
FROM (
    SELECT 1 AS preparation_id, 1 AS student_id, 1 AS teacher_id, 1 AS ballet_scene_id,
           2 AS target_type_id, DATE '2027-03-06' AS target_date, 1 AS status_id,
           'Working on musicality' AS notes
    UNION ALL SELECT 2, 2, 2, 2, 2, '2027-03-07', 2, 'Improve pirouette control'
    UNION ALL SELECT 3, 3, 3, 3, 1, '2027-03-08', 2, 'Polish stage presence'
    UNION ALL SELECT 4, 4, 4, 4, 2, '2027-03-09', 3, 'Ready for dress rehearsal'
    UNION ALL SELECT 5, 5, 5, 5, 2, '2027-03-10', 1, 'Focus on turnout'
    UNION ALL SELECT 6, 6, 6, 6, 1, '2027-03-11', 2, 'Working on musicality'
    UNION ALL SELECT 7, 7, 7, 7, 2, '2027-03-12', 3, 'Improve pirouette control'
    UNION ALL SELECT 8, 8, 8, 8, 2, '2027-03-13', 4, 'Polish stage presence'
    UNION ALL SELECT 9, 9, 9, 9, 1, '2027-03-14', 2, 'Ready for dress rehearsal'
    UNION ALL SELECT 10, 10, 10, 10, 2, '2027-03-15', 1, 'Focus on turnout'
    UNION ALL SELECT 11, 11, 1, 1, 2, '2027-04-16', 1, 'Working on musicality'
    UNION ALL SELECT 12, 12, 2, 2, 1, '2027-04-17', 2, 'Improve pirouette control'
    UNION ALL SELECT 13, 13, 3, 3, 2, '2027-04-18', 2, 'Polish stage presence'
    UNION ALL SELECT 14, 14, 4, 4, 2, '2027-04-19', 3, 'Ready for dress rehearsal'
    UNION ALL SELECT 15, 15, 5, 5, 1, '2027-04-20', 1, 'Focus on turnout'
    UNION ALL SELECT 16, 16, 6, 6, 2, '2027-04-21', 2, 'Working on musicality'
    UNION ALL SELECT 17, 17, 7, 7, 2, '2027-04-22', 3, 'Improve pirouette control'
    UNION ALL SELECT 18, 18, 8, 8, 1, '2027-04-23', 4, 'Polish stage presence'
    UNION ALL SELECT 19, 19, 9, 9, 2, '2027-04-24', 2, 'Ready for dress rehearsal'
    UNION ALL SELECT 20, 20, 10, 10, 2, '2027-04-05', 1, 'Focus on turnout'
) AS seed
LEFT JOIN preparation AS existing ON existing.preparation_id = seed.preparation_id
WHERE existing.preparation_id IS NULL;
