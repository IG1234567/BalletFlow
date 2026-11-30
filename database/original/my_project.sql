-- Databases 8 - Homework | Ballet School | Rebuild verification
-- Safe: ONLY my_project_check is dropped; original database is untouched.
-- Run the entire file once from the beginning in MySQL Workbench.
DROP DATABASE IF EXISTS my_project_check;
CREATE DATABASE my_project_check;
USE my_project_check;

-- SQL upgrade / CREATE TABLE student
CREATE TABLE student (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL
);

-- SQL upgrade / CREATE TABLE teacher
CREATE TABLE teacher (
    teacher_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL
);

-- SQL upgrade / CREATE TABLE studio
CREATE TABLE studio (
    studio_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL
);

-- SQL upgrade / CREATE TABLE class
CREATE TABLE class (
    class_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    teacher_id INT NOT NULL,
    studio_id INT NOT NULL,
    starts_at DATETIME NOT NULL,

    FOREIGN KEY (teacher_id)
        REFERENCES teacher(teacher_id),

    FOREIGN KEY (studio_id)
        REFERENCES studio(studio_id)
);

-- SQL upgrade / CREATE TABLE attendance
CREATE TABLE attendance (
    student_id INT NOT NULL,
    class_id INT NOT NULL,
    attended BOOLEAN NOT NULL,

    PRIMARY KEY (student_id, class_id),

    FOREIGN KEY (student_id)
        REFERENCES student(student_id),

    FOREIGN KEY (class_id)
        REFERENCES class(class_id)
);

-- SQL upgrade / ALTER TABLE student
ALTER TABLE student
ADD COLUMN email VARCHAR(120) NOT NULL UNIQUE;

-- SQL upgrade / ALTER TABLE student
ALTER TABLE student
ADD COLUMN age TINYINT UNSIGNED;

-- SQL upgrade / ALTER TABLE student
ALTER TABLE student
ADD COLUMN enrollment_date DATE NOT NULL DEFAULT (CURRENT_DATE);

-- SQL upgrade / ALTER TABLE student
ALTER TABLE student
ADD CONSTRAINT chk_student_age
CHECK (age BETWEEN 3 AND 100);

-- SQL upgrade / ALTER TABLE class
ALTER TABLE class
DROP FOREIGN KEY class_ibfk_1,
DROP FOREIGN KEY class_ibfk_2;

-- SQL upgrade / ALTER TABLE class
ALTER TABLE class
ADD CONSTRAINT fk_class_teacher
    FOREIGN KEY (teacher_id)
    REFERENCES teacher(teacher_id)
    ON DELETE RESTRICT,
ADD CONSTRAINT fk_class_studio
    FOREIGN KEY (studio_id)
    REFERENCES studio(studio_id)
    ON DELETE RESTRICT;

-- SQL upgrade / ALTER TABLE attendance
ALTER TABLE attendance
DROP FOREIGN KEY attendance_ibfk_1,
DROP FOREIGN KEY attendance_ibfk_2;

-- SQL upgrade / ALTER TABLE attendance
ALTER TABLE attendance
ADD CONSTRAINT fk_attendance_student
    FOREIGN KEY (student_id)
    REFERENCES student(student_id)
    ON DELETE CASCADE,
ADD CONSTRAINT fk_attendance_class
    FOREIGN KEY (class_id)
    REFERENCES class(class_id)
    ON DELETE CASCADE;

-- SQL upgrade / ALTER TABLE teacher
ALTER TABLE teacher
ADD COLUMN email VARCHAR(120) UNIQUE;

-- SQL upgrade / CREATE TABLE student_status
CREATE TABLE student_status (
    status_id INT AUTO_INCREMENT PRIMARY KEY,
    status_name VARCHAR(50) NOT NULL UNIQUE
);

-- SQL upgrade / CREATE TABLE ballet_level
CREATE TABLE ballet_level (
    level_id INT AUTO_INCREMENT PRIMARY KEY,
    level_name VARCHAR(50) NOT NULL UNIQUE,
    level_order INT NOT NULL UNIQUE
);

-- SQL upgrade / ALTER TABLE student
ALTER TABLE student
DROP CONSTRAINT chk_student_age;

-- SQL upgrade / ALTER TABLE student
ALTER TABLE student
ADD COLUMN date_of_birth DATE NULL;

-- SQL upgrade / ALTER TABLE student
ALTER TABLE student
DROP COLUMN age;

-- SQL upgrade / ALTER TABLE student
ALTER TABLE student
ADD COLUMN status_id INT NOT NULL DEFAULT 1,
ADD COLUMN level_id INT NULL;

-- SQL upgrade / ALTER TABLE student
ALTER TABLE student
ADD CONSTRAINT fk_student_status
    FOREIGN KEY (status_id)
    REFERENCES student_status(status_id)
    ON DELETE RESTRICT,
ADD CONSTRAINT fk_student_level
    FOREIGN KEY (level_id)
    REFERENCES ballet_level(level_id)
    ON DELETE RESTRICT;

-- SQL upgrade / CREATE TABLE class_type
CREATE TABLE class_type (
    class_type_id INT AUTO_INCREMENT PRIMARY KEY,
    type_name VARCHAR(50) NOT NULL UNIQUE
);

-- SQL upgrade / ALTER TABLE class
ALTER TABLE class
ADD COLUMN class_type_id INT NULL,
ADD COLUMN level_id INT NULL,
ADD COLUMN ends_at DATETIME NULL;

-- SQL upgrade / ALTER TABLE class
ALTER TABLE class
ADD CONSTRAINT fk_class_type
    FOREIGN KEY (class_type_id)
    REFERENCES class_type(class_type_id)
    ON DELETE RESTRICT,
ADD CONSTRAINT fk_class_level
    FOREIGN KEY (level_id)
    REFERENCES ballet_level(level_id)
    ON DELETE RESTRICT;

-- SQL upgrade / CREATE TABLE payment_type
CREATE TABLE payment_type (
    payment_type_id INT AUTO_INCREMENT PRIMARY KEY,
    type_name VARCHAR(50) NOT NULL UNIQUE
);

-- SQL upgrade / CREATE TABLE payment_status
CREATE TABLE payment_status (
    status_id INT AUTO_INCREMENT PRIMARY KEY,
    status_name VARCHAR(50) NOT NULL UNIQUE
);

-- SQL upgrade / CREATE TABLE payment
CREATE TABLE payment (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,

    student_id INT NOT NULL,
    payment_type_id INT NOT NULL,
    status_id INT NOT NULL DEFAULT 1,

    amount DECIMAL(10,2) NOT NULL,
    currency CHAR(3) NOT NULL DEFAULT 'EUR',

    payment_date DATE NULL,
    due_date DATE NULL,

    reference VARCHAR(100),
    note VARCHAR(200),

    CONSTRAINT chk_payment_amount
        CHECK (amount >= 0),

    CONSTRAINT fk_payment_student
        FOREIGN KEY (student_id)
        REFERENCES student(student_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_payment_type
        FOREIGN KEY (payment_type_id)
        REFERENCES payment_type(payment_type_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_payment_status
        FOREIGN KEY (status_id)
        REFERENCES payment_status(status_id)
        ON DELETE RESTRICT
);

-- SQL upgrade / CREATE TABLE ballet_scene
CREATE TABLE ballet_scene (
    ballet_scene_id INT AUTO_INCREMENT PRIMARY KEY,

    title VARCHAR(100) NOT NULL,
    composer VARCHAR(100),
    description VARCHAR(200)
);

-- SQL upgrade / CREATE TABLE target_type
CREATE TABLE target_type (
    target_type_id INT AUTO_INCREMENT PRIMARY KEY,
    type_name VARCHAR(50) NOT NULL UNIQUE
);

-- SQL upgrade / CREATE TABLE preparation_status
CREATE TABLE preparation_status (
    status_id INT AUTO_INCREMENT PRIMARY KEY,
    status_name VARCHAR(50) NOT NULL UNIQUE
);

-- SQL upgrade / CREATE TABLE preparation
CREATE TABLE preparation (
    preparation_id INT AUTO_INCREMENT PRIMARY KEY,

    student_id INT NOT NULL,
    teacher_id INT NOT NULL,
    ballet_scene_id INT NOT NULL,

    target_type_id INT NOT NULL,
    target_date DATE NOT NULL,

    status_id INT NOT NULL DEFAULT 1,

    notes VARCHAR(200),

    CONSTRAINT fk_preparation_student
        FOREIGN KEY (student_id)
        REFERENCES student(student_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_preparation_teacher
        FOREIGN KEY (teacher_id)
        REFERENCES teacher(teacher_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_preparation_scene
        FOREIGN KEY (ballet_scene_id)
        REFERENCES ballet_scene(ballet_scene_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_preparation_target
        FOREIGN KEY (target_type_id)
        REFERENCES target_type(target_type_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_preparation_status
        FOREIGN KEY (status_id)
        REFERENCES preparation_status(status_id)
        ON DELETE RESTRICT
);

-- Homework 6 - sample data, parent/reference tables first
-- These INSERT statements come from the Homework 6 export.

INSERT INTO `student_status` VALUES
(1,'ACTIVE'),
(3,'GRADUATED'),
(4,'LEFT'),
(2,'PAUSED');

INSERT INTO `ballet_level` VALUES
(1,'Beginner',1),
(2,'Intermediate',2),
(3,'Advanced',3),
(4,'Pre-Professional',4);

INSERT INTO `class_type` VALUES
(1,'Ballet Technique'),
(4,'Contemporary'),
(2,'Pointe'),
(5,'Private Lesson'),
(3,'Repertoire');

INSERT INTO `payment_type` VALUES
(3,'CLASS_PACKAGE'),
(5,'COMPETITION_FEE'),
(4,'COSTUME'),
(1,'MEMBERSHIP_FEE'),
(6,'OTHER'),
(2,'PRIVATE_LESSON');

INSERT INTO `payment_status` VALUES
(4,'CANCELLED'),
(2,'PAID'),
(3,'PARTIALLY_PAID'),
(1,'PENDING'),
(5,'REFUNDED');

INSERT INTO `ballet_scene` VALUES
(1,'Swan Lake - Odette Variation','Pyotr Ilyich Tchaikovsky','Classical solo variation'),
(2,'Swan Lake - Black Swan','Pyotr Ilyich Tchaikovsky','Odile variation'),
(3,'The Nutcracker - Sugar Plum Fairy','Pyotr Ilyich Tchaikovsky','Classical variation'),
(4,'The Nutcracker - Waltz of the Flowers','Pyotr Ilyich Tchaikovsky','Ensemble performance'),
(5,'Giselle - Act I Variation','Adolphe Adam','Romantic ballet solo'),
(6,'Giselle - Peasant Pas de Deux','Adolphe Adam','Classical duet'),
(7,'Don Quixote - Kitri Variation','Ludwig Minkus','Virtuoso solo'),
(8,'La Bayadere - Kingdom of the Shades','Ludwig Minkus','Classical ensemble'),
(9,'Sleeping Beauty - Aurora Variation','Pyotr Ilyich Tchaikovsky','Classical solo'),
(10,'Coppelia - Swanilda Variation','Leo Delibes','Characterful solo');

INSERT INTO `target_type` VALUES
(3,'AUDITION'),
(2,'COMPETITION'),
(1,'PERFORMANCE');

INSERT INTO `preparation_status` VALUES
(5,'CANCELLED'),
(4,'COMPLETED'),
(2,'IN_PROGRESS'),
(1,'PLANNED'),
(3,'READY');

INSERT INTO `teacher` VALUES
(1,'Elena Petrova','elena.petrova@balletschool.example'),
(2,'Marco Bellini','marco.bellini@balletschool.example'),
(3,'Sofia Laurent','sofia.laurent@balletschool.example'),
(4,'Daniel Kim','daniel.kim@balletschool.example'),
(5,'Isabella Rossi','isabella.rossi@balletschool.example'),
(6,'Nina Volkov','nina.volkov@balletschool.example'),
(7,'Oliver Grant','oliver.grant@balletschool.example'),
(8,'Camila Duarte','camila.duarte@balletschool.example'),
(9,'Julien Moreau','julien.moreau@balletschool.example'),
(10,'Maya Chen','maya.chen@balletschool.example');

INSERT INTO `studio` VALUES
(1,'Grand Studio'),
(2,'Mirror Hall'),
(3,'Pointe Room'),
(4,'Black Box Theatre'),
(5,'Private Coaching Studio');

INSERT INTO `student` VALUES
(1,'Anna Smith','anna@example.com','2026-10-28','2010-06-18',1,3),
(2,'Emma Williams','emma.williams@balletschool.example','2026-09-03','2011-04-12',1,2),
(3,'Lukas Novak','lukas.novak@balletschool.example','2026-09-04','2009-11-03',1,3),
(4,'Mia Garcia','mia.garcia@balletschool.example','2026-09-05','2012-07-21',1,2),
(5,'Noah Brown','noah.brown@balletschool.example','2026-09-06','2010-02-18',1,2),
(6,'Sophie Martin','sophie.martin@balletschool.example','2026-09-07','2008-09-09',1,4),
(7,'Olivia Taylor','olivia.taylor@balletschool.example','2026-09-08','2013-01-25',1,1),
(8,'Leo Fischer','leo.fischer@balletschool.example','2026-09-09','2011-12-02',1,2),
(9,'Amelia Clark','amelia.clark@balletschool.example','2026-09-10','2009-05-30',1,3),
(10,'Eva Nowak','eva.nowak@balletschool.example','2026-09-11','2010-08-14',1,3),
(11,'Hugo Silva','hugo.silva@balletschool.example','2026-09-12','2012-03-06',1,1),
(12,'Charlotte Lee','charlotte.lee@balletschool.example','2026-09-13','2007-10-19',1,4),
(13,'Gabriel Costa','gabriel.costa@balletschool.example','2026-09-14','2009-06-11',1,3),
(14,'Zoe Anderson','zoe.anderson@balletschool.example','2026-09-15','2013-04-08',1,1),
(15,'Alice Dubois','alice.dubois@balletschool.example','2026-09-16','2011-09-27',2,2),
(16,'Maxim Ivanov','maxim.ivanov@balletschool.example','2026-09-17','2008-12-15',1,4),
(17,'Clara Jensen','clara.jensen@balletschool.example','2026-09-18','2010-01-04',1,3),
(18,'Ethan Wilson','ethan.wilson@balletschool.example','2026-09-19','2012-10-23',1,2),
(19,'Lily Evans','lily.evans@balletschool.example','2026-09-20','2009-03-17',1,3),
(20,'Theo Bernard','theo.bernard@balletschool.example','2026-09-01','2011-06-05',1,2),
(21,'Grace Murphy','grace.murphy@balletschool.example','2026-09-02','2008-07-28',3,4);

INSERT INTO `class` VALUES
(1,'Beginner Ballet A',1,1,'2026-11-02 16:00:00',1,1,'2026-11-02 17:00:00'),
(2,'Beginner Ballet B',2,2,'2026-11-02 17:00:00',1,1,'2026-11-02 18:00:00'),
(3,'Intermediate Technique A',3,3,'2026-11-02 18:00:00',1,2,'2026-11-02 19:00:00'),
(4,'Intermediate Technique B',4,4,'2026-11-02 19:00:00',1,2,'2026-11-02 20:00:00'),
(5,'Advanced Ballet Technique',5,5,'2026-11-03 16:00:00',1,3,'2026-11-03 17:00:00'),
(6,'Pre-Professional Technique',6,1,'2026-11-03 17:00:00',1,4,'2026-11-03 18:00:00'),
(7,'Pointe Foundations',7,2,'2026-11-03 18:00:00',2,2,'2026-11-03 19:00:00'),
(8,'Pointe Intermediate',8,3,'2026-11-03 19:00:00',2,3,'2026-11-03 20:00:00'),
(9,'Pointe Advanced',9,4,'2026-11-04 16:00:00',2,4,'2026-11-04 17:00:00'),
(10,'Repertoire: Swan Lake',10,5,'2026-11-04 17:00:00',3,3,'2026-11-04 18:00:00'),
(11,'Repertoire: Giselle',1,1,'2026-11-04 18:00:00',3,4,'2026-11-04 19:00:00'),
(12,'Repertoire: Nutcracker',2,2,'2026-11-04 19:00:00',3,2,'2026-11-04 20:00:00'),
(13,'Contemporary Foundations',3,3,'2026-11-05 16:00:00',4,1,'2026-11-05 17:00:00'),
(14,'Contemporary Intermediate',4,4,'2026-11-05 17:00:00',4,2,'2026-11-05 18:00:00'),
(15,'Contemporary Advanced',5,5,'2026-11-05 18:00:00',4,3,'2026-11-05 19:00:00'),
(16,'Private Coaching: Anna',6,1,'2026-11-05 19:00:00',5,3,'2026-11-05 20:00:00'),
(17,'Private Coaching: Sophie',7,2,'2026-11-06 16:00:00',5,4,'2026-11-06 17:00:00'),
(18,'Private Coaching: Maxim',8,3,'2026-11-06 17:00:00',5,4,'2026-11-06 18:00:00'),
(19,'Competition Rehearsal',9,4,'2026-11-06 18:00:00',3,4,'2026-11-06 19:00:00'),
(20,'Stage Performance Rehearsal',10,5,'2026-11-06 19:00:00',3,3,'2026-11-06 20:00:00');

INSERT INTO `attendance` VALUES
(1,1,1),
(1,6,1),
(2,2,1),
(2,7,1),
(3,3,1),
(3,8,1),
(4,4,1),
(4,9,0),
(5,5,0),
(5,10,1),
(6,6,1),
(6,11,1),
(7,7,1),
(7,12,1),
(8,8,1),
(8,13,0),
(9,9,1),
(9,14,1),
(10,10,0),
(10,15,1),
(11,11,1),
(12,12,1),
(13,13,1),
(14,14,1),
(15,15,0),
(16,16,1),
(17,17,1),
(18,18,1),
(19,19,1),
(20,20,0);

INSERT INTO `payment` VALUES
(1,1,1,2,85.00,'EUR','2026-10-02','2026-11-02','BS-2026-0001','Monthly tuition'),
(2,2,2,2,45.00,'EUR','2026-10-03','2026-11-03','BS-2026-0002','One-to-one coaching'),
(3,3,5,1,65.00,'EUR',NULL,'2026-11-04','BS-2026-0003','Competition registration'),
(4,4,4,3,120.00,'EUR','2026-10-05','2026-11-05','BS-2026-0004','Costume contribution'),
(5,5,3,2,160.00,'EUR','2026-10-06','2026-11-06','BS-2026-0005','Five-class package'),
(6,6,1,2,85.00,'EUR','2026-10-07','2026-11-07','BS-2026-0006','Monthly tuition'),
(7,7,2,1,45.00,'EUR',NULL,'2026-11-08','BS-2026-0007','One-to-one coaching'),
(8,8,1,2,85.00,'EUR','2026-10-09','2026-11-09','BS-2026-0008','Monthly tuition'),
(9,9,5,4,65.00,'EUR',NULL,'2026-11-10','BS-2026-0009','Competition registration'),
(10,10,4,5,120.00,'EUR','2026-10-11','2026-11-11','BS-2026-0010','Costume contribution'),
(11,11,1,2,85.00,'EUR','2026-10-12','2026-11-12','BS-2026-0011','Monthly tuition'),
(12,12,2,2,45.00,'EUR','2026-10-13','2026-11-13','BS-2026-0012','One-to-one coaching'),
(13,13,5,1,65.00,'EUR',NULL,'2026-11-14','BS-2026-0013','Competition registration'),
(14,14,4,3,120.00,'EUR','2026-10-15','2026-11-15','BS-2026-0014','Costume contribution'),
(15,15,3,2,160.00,'EUR','2026-10-16','2026-11-16','BS-2026-0015','Five-class package'),
(16,16,1,2,85.00,'EUR','2026-10-17','2026-11-17','BS-2026-0016','Monthly tuition'),
(17,17,2,1,45.00,'EUR',NULL,'2026-11-18','BS-2026-0017','One-to-one coaching'),
(18,18,1,2,85.00,'EUR','2026-10-19','2026-11-19','BS-2026-0018','Monthly tuition'),
(19,19,5,4,65.00,'EUR',NULL,'2026-11-20','BS-2026-0019','Competition registration'),
(20,20,4,5,120.00,'EUR','2026-10-21','2026-11-01','BS-2026-0020','Costume contribution');

INSERT INTO `preparation` VALUES
(1,1,1,1,2,'2027-03-06',1,'Working on musicality'),
(2,2,2,2,2,'2027-03-07',2,'Improve pirouette control'),
(3,3,3,3,1,'2027-03-08',2,'Polish stage presence'),
(4,4,4,4,2,'2027-03-09',3,'Ready for dress rehearsal'),
(5,5,5,5,2,'2027-03-10',1,'Focus on turnout'),
(6,6,6,6,1,'2027-03-11',2,'Working on musicality'),
(7,7,7,7,2,'2027-03-12',3,'Improve pirouette control'),
(8,8,8,8,2,'2027-03-13',4,'Polish stage presence'),
(9,9,9,9,1,'2027-03-14',2,'Ready for dress rehearsal'),
(10,10,10,10,2,'2027-03-15',1,'Focus on turnout'),
(11,11,1,1,2,'2027-04-16',1,'Working on musicality'),
(12,12,2,2,1,'2027-04-17',2,'Improve pirouette control'),
(13,13,3,3,2,'2027-04-18',2,'Polish stage presence'),
(14,14,4,4,2,'2027-04-19',3,'Ready for dress rehearsal'),
(15,15,5,5,1,'2027-04-20',1,'Focus on turnout'),
(16,16,6,6,2,'2027-04-21',2,'Working on musicality'),
(17,17,7,7,2,'2027-04-22',3,'Improve pirouette control'),
(18,18,8,8,1,'2027-04-23',4,'Polish stage presence'),
(19,19,9,9,2,'2027-04-24',2,'Ready for dress rehearsal'),
(20,20,10,10,2,'2027-04-05',1,'Focus on turnout');

-- Homework 6 - valid UPDATE demonstration (safe primary-key WHERE)
UPDATE student SET level_id = 2 WHERE student_id = 2;

-- Homework 7 - optional note column for COUNT(column) practice
-- Applied AFTER the original CREATE/ALTER statements and INSERT statements.
ALTER TABLE payment ADD COLUMN audit_note VARCHAR(100) NULL;
UPDATE payment SET audit_note = 'Verified receipt' WHERE payment_id IN (1, 2, 3);

-- Rebuild checks (these queries must run without error)
SELECT COUNT(*) AS students FROM student;
SELECT COUNT(*) AS payments FROM payment;
SELECT COUNT(*) AS attendance_records FROM attendance;
SELECT COUNT(*) AS payments_with_note FROM payment WHERE audit_note IS NOT NULL;
