-- BalletFlow tables, in foreign-key order.
-- The shape matches the final schema in database/original/my_project.sql.
-- CREATE TABLE IF NOT EXISTS does not delete rows that are already present.
-- `class` keeps the assignment table name. The name is quoted in this script.
-- CLASS is not a reserved word in MySQL 8. The quotes do not rename the table.

USE balletflow;

CREATE TABLE IF NOT EXISTS student_status (
    status_id INT AUTO_INCREMENT PRIMARY KEY,
    status_name VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS ballet_level (
    level_id INT AUTO_INCREMENT PRIMARY KEY,
    level_name VARCHAR(50) NOT NULL UNIQUE,
    level_order INT NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS teacher (
    teacher_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(120) UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS studio (
    studio_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS class_type (
    class_type_id INT AUTO_INCREMENT PRIMARY KEY,
    type_name VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS student (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    enrollment_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    date_of_birth DATE NULL,
    status_id INT NOT NULL DEFAULT 1,
    level_id INT NULL,
    CONSTRAINT fk_student_status
        FOREIGN KEY (status_id) REFERENCES student_status (status_id)
        ON DELETE RESTRICT,
    CONSTRAINT fk_student_level
        FOREIGN KEY (level_id) REFERENCES ballet_level (level_id)
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `class` (
    class_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    teacher_id INT NOT NULL,
    studio_id INT NOT NULL,
    starts_at DATETIME NOT NULL,
    class_type_id INT NULL,
    level_id INT NULL,
    ends_at DATETIME NULL,
    CONSTRAINT fk_class_teacher
        FOREIGN KEY (teacher_id) REFERENCES teacher (teacher_id)
        ON DELETE RESTRICT,
    CONSTRAINT fk_class_studio
        FOREIGN KEY (studio_id) REFERENCES studio (studio_id)
        ON DELETE RESTRICT,
    CONSTRAINT fk_class_type
        FOREIGN KEY (class_type_id) REFERENCES class_type (class_type_id)
        ON DELETE RESTRICT,
    CONSTRAINT fk_class_level
        FOREIGN KEY (level_id) REFERENCES ballet_level (level_id)
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS attendance (
    student_id INT NOT NULL,
    class_id INT NOT NULL,
    attended BOOLEAN NOT NULL,
    PRIMARY KEY (student_id, class_id),
    CONSTRAINT fk_attendance_student
        FOREIGN KEY (student_id) REFERENCES student (student_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_attendance_class
        FOREIGN KEY (class_id) REFERENCES `class` (class_id)
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS payment_type (
    payment_type_id INT AUTO_INCREMENT PRIMARY KEY,
    type_name VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS payment_status (
    status_id INT AUTO_INCREMENT PRIMARY KEY,
    status_name VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS payment (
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
    audit_note VARCHAR(100) NULL,
    CONSTRAINT chk_payment_amount CHECK (amount >= 0),
    CONSTRAINT fk_payment_student
        FOREIGN KEY (student_id) REFERENCES student (student_id)
        ON DELETE RESTRICT,
    CONSTRAINT fk_payment_type
        FOREIGN KEY (payment_type_id) REFERENCES payment_type (payment_type_id)
        ON DELETE RESTRICT,
    CONSTRAINT fk_payment_status
        FOREIGN KEY (status_id) REFERENCES payment_status (status_id)
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS ballet_scene (
    ballet_scene_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(100) NOT NULL,
    composer VARCHAR(100),
    description VARCHAR(200)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS target_type (
    target_type_id INT AUTO_INCREMENT PRIMARY KEY,
    type_name VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS preparation_status (
    status_id INT AUTO_INCREMENT PRIMARY KEY,
    status_name VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS preparation (
    preparation_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    teacher_id INT NOT NULL,
    ballet_scene_id INT NOT NULL,
    target_type_id INT NOT NULL,
    target_date DATE NOT NULL,
    status_id INT NOT NULL DEFAULT 1,
    notes VARCHAR(200),
    CONSTRAINT fk_preparation_student
        FOREIGN KEY (student_id) REFERENCES student (student_id)
        ON DELETE RESTRICT,
    CONSTRAINT fk_preparation_teacher
        FOREIGN KEY (teacher_id) REFERENCES teacher (teacher_id)
        ON DELETE RESTRICT,
    CONSTRAINT fk_preparation_scene
        FOREIGN KEY (ballet_scene_id) REFERENCES ballet_scene (ballet_scene_id)
        ON DELETE RESTRICT,
    CONSTRAINT fk_preparation_target
        FOREIGN KEY (target_type_id) REFERENCES target_type (target_type_id)
        ON DELETE RESTRICT,
    CONSTRAINT fk_preparation_status
        FOREIGN KEY (status_id) REFERENCES preparation_status (status_id)
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
