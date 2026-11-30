-- ============================================
-- DATABASES 8 - HOMEWORK
-- Project: Ballet School
-- Original Homework 7 queries: 2026-11-14
-- ============================================

USE my_project_check;


-- Q0a. WHERE + AND
-- Which students are active and have an Advanced ballet level?

SELECT student_id, name, status_id, level_id
FROM student
WHERE status_id = 1 AND level_id = 3;

-- rows returned: 7


-- Q0b. LIKE
-- Which ballet classes have names containing "Pointe"?

SELECT class_id, name
FROM class
WHERE name LIKE '%Pointe%';

-- rows returned: 3


-- Q0c. IS NULL
-- Which payments have no payment date recorded?

SELECT payment_id, student_id, amount, payment_date
FROM payment
WHERE payment_date IS NULL;

-- rows returned: 6


-- Q0d. ORDER BY + LIMIT
-- What are the five highest payment amounts?

SELECT payment_id, student_id, amount
FROM payment
ORDER BY amount DESC, payment_id ASC
LIMIT 5;

-- rows returned: 5


-- Q0e. INVALID SELECT
-- Can we select a column that does not exist in the student table?

/*
SELECT student_id, name, salary
FROM student;
*/

-- rows returned: 0 (query failed)
-- Error Code: 1054. Unknown column 'salary' in 'field list'
-- 0	8	20:49:52	SELECT student_id, name, salary FROM student LIMIT 0, 1000	Error Code: 1054. Unknown column 'salary' in 'field list'	0.000 sec

-- 2026-11-22
-- Q1. COUNT(*) + COUNT(column)
-- How many payments exist, and how many have a payment date?

SELECT
    COUNT(*) AS total_payments,
    COUNT(payment_date) AS payments_with_date
FROM payment;

-- Expected result:
-- total_payments = 20
-- payments_with_date = 14

-- Explanation:
-- COUNT(*) counts all rows, while COUNT(payment_date)
-- excludes rows where payment_date is NULL.

-- Q2. GROUP BY + COUNT + SUM
-- How many attendance records and attended classes does each student have?

SELECT
    student_id,
    COUNT(*) AS attendance_records,
    SUM(attended) AS attended_classes
FROM attendance
GROUP BY student_id
ORDER BY attended_classes DESC, student_id ASC;

-- Expected rows returned: 20

-- Q3. GROUP BY + HAVING
-- Which students have at least two attendance records?

SELECT
    student_id,
    COUNT(*) AS attendance_records,
    SUM(attended) AS attended_classes
FROM attendance
GROUP BY student_id
HAVING COUNT(*) >= 2
ORDER BY attended_classes DESC, student_id ASC;

-- Expected rows returned: 10

-- INVALID QUERY
-- Can we use SUM() directly in a WHERE condition?

/*
SELECT
    student_id,
    SUM(attended) AS attended_classes
FROM attendance
WHERE SUM(attended) > 1
GROUP BY student_id;
*/

-- Expected MySQL error:
-- Error Code: 1111. Invalid use of group function
-- 01:56:11	SELECT     student_id,     SUM(attended) AS attended_classes FROM attendance WHERE SUM(attended) > 1 GROUP BY student_id LIMIT 0, 1000	Error Code: 1111. Invalid use of group function	0.000 sec

-- ============================================
-- DATABASES 9 - HOMEWORK | Ballet School
-- Required queries Q4-Q6
-- Expected results calculated from my_project.sql sample data.
-- Verify first rows and row counts in MySQL Workbench before submission.
-- Existing date columns mean no ALTER or UPDATE is required.
-- ============================================

-- Q4. DATEDIFF
-- How many days has each student been enrolled as of December 1, 2026?
SELECT student_id, name, enrollment_date,
       DATEDIFF('2026-12-01', enrollment_date) AS days
FROM student
ORDER BY student_id;
-- Expected first result row: 1 | Anna Smith | 2026-10-28 | 34
-- Expected rows returned: 21

-- Q5. CONCAT + IFNULL
-- How can each payment be displayed as a readable card, including a missing payment date?
SELECT payment_id,
       CONCAT('Payment ', payment_id, ': ', amount, ' ', currency,
              ' - date: ', IFNULL(CAST(payment_date AS CHAR), 'not recorded')) AS card
FROM payment
ORDER BY payment_id;
-- Expected first result row: 1 | Payment 1: 85.00 EUR - date: 2026-10-02
-- Expected rows returned: 20

-- Q6. GROUP BY MONTH + COUNT + ROUND + AVG
-- How many payment records are there per payment month, and what is their average amount?
SELECT MONTH(payment_date) AS month,
       COUNT(*) AS how_many,
       ROUND(AVG(amount), 2) AS average
FROM payment
GROUP BY MONTH(payment_date)
ORDER BY month;
-- Expected first result row: NULL | 6 | 58.33
-- Expected rows returned: 2
-- The NULL group contains records without a payment date.
-- October: 10 | 14 | 100.00
-- Amounts represent payment records, not necessarily collected revenue.

-- Homework 9. INVALID DATE (run separately to obtain the real error)
-- Can a student be inserted with a nonexistent enrollment date?
-- Keep commented out when running the entire file.
/*
INSERT INTO student (name, email, enrollment_date, status_id)
VALUES ('Invalid Date Test', 'invalid.date.hw9@example.com', '2026-02-30', 1);
*/
-- Expected error in strict MySQL mode: Error Code: 1292. Incorrect date value.
-- Actual MySQL error: [paste the real Workbench error here]
-- Rows inserted: expected 0 
-- 0	30	20:20:25	INSERT INTO student (name, email, enrollment_date, status_id)
-- VALUES ('Invalid Date Test', 'invalid.date.hw9@example.com', '2026-02-30', 1)	Error Code: 1292. Incorrect date value: '2026-02-30' for column 'enrollment_date' at row 1	0.047 sec

-- Homework 9. Explanation
-- I calculate the number of days since enrollment from enrollment_date instead of storing it because the value changes with the reference date and storing it could make the data inconsistent.

-- ============================================
-- OTHER PRACTICE - additional variants
-- ============================================

-- Q4a. TIMESTAMPDIFF (YEAR)
-- How old is each student in completed years as of December 1, 2026?
SELECT student_id, name, date_of_birth,
       TIMESTAMPDIFF(YEAR, date_of_birth, '2026-12-01') AS age_years
FROM student
ORDER BY student_id;
-- Expected first result row: 1 | Anna Smith | 2010-06-18 | 16
-- Expected rows returned: 21

-- Q4b. DATE_ADD
-- What is the date 30 days after the fixed reference date for a follow-up review of each preparation?
SELECT preparation_id, target_date,
       DATE_ADD('2026-12-01', INTERVAL 30 DAY) AS review_date
FROM preparation
ORDER BY preparation_id;
-- Expected first result row: 1 | 2027-03-06 | 2026-12-31
-- Expected rows returned: 20
-- The review date is a hypothetical scheduling example, not stored data.

-- Q4c. DATEDIFF (future event)
-- How many days remain until each planned target date as of December 1, 2026?
SELECT preparation_id, target_date,
       DATEDIFF(target_date, '2026-12-01') AS days_remaining
FROM preparation
ORDER BY preparation_id;
-- Expected first result row: 1 | 2027-03-06 | 95
-- Expected rows returned: 20

-- Q4d. TIMESTAMPDIFF (MINUTE)
-- How many minutes does each ballet class last?
SELECT class_id, name,
       TIMESTAMPDIFF(MINUTE, starts_at, ends_at) AS duration_min
FROM class
ORDER BY class_id;
-- Expected first result row: 1 | Beginner Ballet A | 60
-- Expected rows returned: 20

-- Q5a. CASE
-- How can student status codes be displayed as readable labels?
SELECT student_id, name,
       CASE status_id
           WHEN 1 THEN 'Active'
           WHEN 2 THEN 'Paused'
           WHEN 3 THEN 'Graduated'
           WHEN 4 THEN 'Left'
           ELSE 'Unknown'
       END AS status_label
FROM student
ORDER BY student_id;
-- Expected first result row: 1 | Anna Smith | Active
-- Expected rows returned: 21

-- Q5b. CONCAT + CASE + date comparison
-- How can each payment record show whether its due date has passed without a recorded payment date?
SELECT payment_id,
       CONCAT(amount, ' ', currency, ' - ',
           CASE
               WHEN payment_date IS NOT NULL THEN 'Payment date recorded'
               WHEN due_date IS NULL THEN 'No due date'
               WHEN status_id = 4 THEN 'Cancelled'
               WHEN due_date < '2026-12-01' THEN 'Past due date, no payment date'
               ELSE 'Not yet past due date'
           END) AS payment_card
FROM payment
ORDER BY payment_id;
-- Expected first result row: 1 | 85.00 EUR - Payment date recorded
-- Expected rows returned: 20

-- Q5c. CHAR_LENGTH + LENGTH + UPPER
-- What are the character and byte lengths of student names and their uppercase forms?
SELECT student_id, name, CHAR_LENGTH(name) AS characters,
       LENGTH(name) AS bytes, UPPER(name) AS uppercase_name
FROM student
ORDER BY student_id;
-- Expected first result row: 1 | Anna Smith | 10 | 10 | ANNA SMITH
-- Expected rows returned: 21

-- Q5d. LOWER + CONCAT
-- How can teacher names and lowercase email addresses be combined into contact cards?
SELECT teacher_id,
       CONCAT(name, ' - ', IFNULL(LOWER(email), 'no email')) AS contact_card
FROM teacher
ORDER BY teacher_id;
-- Expected first result row: 1 | Elena Petrova - elena.petrova@balletschool.example
-- Expected rows returned: 10

-- Q6a. GROUP BY MONTH + AVG (student age)
-- How many students enrolled each month and what is their average age on December 1, 2026?
SELECT MONTH(enrollment_date) AS month, COUNT(*) AS how_many,
       ROUND(AVG(TIMESTAMPDIFF(YEAR, date_of_birth, '2026-12-01')), 2) AS average_age
FROM student
GROUP BY MONTH(enrollment_date)
ORDER BY month;
-- Expected first result row: 9 | 20 | 15.75
-- Expected rows returned: 2

-- Q6b. GROUP BY YEAR + COUNT + AVG
-- How many payment records are there per payment year and what is their average amount?
SELECT YEAR(payment_date) AS payment_year, COUNT(*) AS how_many,
       ROUND(AVG(amount), 2) AS average
FROM payment
GROUP BY YEAR(payment_date)
ORDER BY payment_year;
-- Expected first result row: NULL | 6 | 58.33
-- Expected rows returned: 2

-- Q6c. GROUP BY MONTH + COUNT + AVG (preparation)
-- How many preparations have target dates in each month and what is the average number of days until those dates?
SELECT MONTH(target_date) AS month, COUNT(*) AS how_many,
       ROUND(AVG(DATEDIFF(target_date, '2026-12-01')), 2) AS average_days_remaining
FROM preparation
GROUP BY MONTH(target_date)
ORDER BY month;
-- Expected first result row: 3 | 10 | 99.50
-- Expected rows returned: 2

-- Q6d. GROUP BY YEAR + MONTH + SUM + AVG
-- What are the number, total and average amount of payment records by due year and month?
SELECT YEAR(due_date) AS due_year, MONTH(due_date) AS due_month,
       COUNT(*) AS how_many, SUM(amount) AS total,
       ROUND(AVG(amount), 2) AS average
FROM payment
GROUP BY YEAR(due_date), MONTH(due_date)
ORDER BY due_year, due_month;
-- Expected first result row: 2026 | 11 | 20 | 1750.00 | 87.50
-- Expected rows returned: 1
