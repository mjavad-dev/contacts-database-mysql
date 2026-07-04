-- ================================================================
-- Contacts Management System Database
-- contacts_db.sql
-- ================================================================

-- ایجاد دیتابیس
CREATE DATABASE IF NOT EXISTS contacts_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_persian_ci;

USE contacts_db;

-- ================================================================
-- جدول اول: groups
-- ================================================================
CREATE TABLE groups (
    id          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(50)  NOT NULL,
    description VARCHAR(255),
    color       VARCHAR(7)   DEFAULT '#3B82F6',
    created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_persian_ci;

-- ================================================================
-- جدول دوم: contacts
-- ================================================================
CREATE TABLE contacts (
    id         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50)  NOT NULL,
    last_name  VARCHAR(50)  NOT NULL,
    email      VARCHAR(255),
    address    TEXT,
    notes      TEXT,
    birthday   DATE,
    group_id   INT UNSIGNED,
    is_favorite TINYINT(1)  DEFAULT 0,
    is_active  TINYINT(1)   DEFAULT 1,
    created_at TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
                            ON UPDATE CURRENT_TIMESTAMP,

    FOREIGN KEY (group_id) REFERENCES groups(id)
        ON DELETE SET NULL
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_persian_ci;

-- ================================================================
-- جدول سوم: phones
-- ================================================================
CREATE TABLE phones (
    id           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    contact_id   INT UNSIGNED NOT NULL,
    phone_number VARCHAR(15)  NOT NULL,
    phone_type   ENUM('mobile', 'home', 'work', 'other') DEFAULT 'mobile',
    is_primary   TINYINT(1)   DEFAULT 0,
    created_at   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (contact_id) REFERENCES contacts(id)
        ON DELETE CASCADE
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_persian_ci;

-- ================================================================
-- ایندکس‌های بهینه‌سازی
-- ================================================================

-- ایندکس ترکیبی روی نام برای جستجو
CREATE INDEX idx_contacts_name
    ON contacts(first_name, last_name);

-- ایندکس یکتا روی ایمیل
CREATE UNIQUE INDEX idx_contacts_email
    ON contacts(email);

-- ایندکس روی شماره تلفن
CREATE INDEX idx_phones_number
    ON phones(phone_number);

-- ================================================================
-- داده‌های اولیه: گروه‌های پیش‌فرض
-- ================================================================
INSERT INTO groups (name, description, color) VALUES
    ('خانواده', 'اعضای خانواده و بستگان',       '#EF4444'),
    ('دوستان',  'دوستان و آشنایان',              '#22C55E'),
    ('همکاران', 'همکاران محل کار',               '#3B82F6'),
    ('مشتریان', 'مشتریان و طرف‌های تجاری',       '#F59E0B');

-- ================================================================
-- داده‌های نمونه: مخاطبین
-- ================================================================
INSERT INTO contacts (first_name, last_name, email, group_id, is_favorite) VALUES
    ('علی',   'احمدی',   'ali@example.com',    1, 1),
    ('مریم',  'رضایی',   'maryam@example.com', 2, 0),
    ('رضا',   'محمدی',   'reza@example.com',   3, 1),
    ('زهرا',  'کریمی',   'zahra@example.com',  1, 0),
    ('امیر',  'حسینی',   'amir@example.com',   4, 0);

-- ================================================================
-- داده‌های نمونه: شماره تلفن‌ها
-- ================================================================
INSERT INTO phones (contact_id, phone_number, phone_type, is_primary) VALUES
    (1, '09121234567', 'mobile', 1),   -- علی: موبایل (اصلی)
    (1, '02112345678', 'home',   0),   -- علی: منزل
    (2, '09351234567', 'mobile', 1),   -- مریم: موبایل (اصلی)
    (3, '09131234567', 'mobile', 1),   -- رضا: موبایل (اصلی)
    (3, '03112345678', 'work',   0),   -- رضا: محل کار
    (4, '09361234567', 'mobile', 1),   -- زهرا: موبایل (اصلی)
    (5, '09151234567', 'mobile', 1),   -- امیر: موبایل (اصلی)
    (5, '05112345678', 'work',   0);   -- امیر: محل کار

-- ================================================================
-- تست روابط: کوئری بررسی صحت داده‌ها
-- ================================================================
SELECT
    c.first_name,
    c.last_name,
    g.name        AS group_name,
    p.phone_number,
    p.phone_type
FROM contacts c
LEFT JOIN groups g ON c.group_id = g.id
LEFT JOIN phones p ON p.contact_id = c.id
ORDER BY c.first_name;
