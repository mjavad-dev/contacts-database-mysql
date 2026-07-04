موضوع و محتوای جلسه:
پروژه سیستم مدیریت مخاطبین

از تحلیل نیازمندی تا پیاده‌سازی دیتابیس کامل

در این جلسه، تمام مفاهیم آموخته‌شده در قالب یک پروژه واقعی پیاده‌سازی می‌شود.
طراحی دیتابیس یک سیستم مدیریت مخاطبین از صفر تا صد انجام خواهد شد.

مدرس

لقمان آوند

نوع جلسه

پروژه عملی
=======
مرحله اول
تحلیل نیازمندی‌ها
سؤالات کلیدی:
۱

چه اطلاعاتی از هر مخاطب ذخیره می‌شود؟

۲

آیا مخاطبین دسته‌بندی می‌شوند؟

۳

آیا هر مخاطب می‌تواند چند شماره تلفن داشته باشد؟

۴

آیا نیاز به جستجو در مخاطبین وجود دارد؟

۵

آیا مخاطبین حذف می‌شوند یا غیرفعال؟

نیازمندی‌های پروژه:
ذخیره نام، نام خانوادگی، ایمیل، شماره تلفن
امکان دسته‌بندی (خانواده، دوستان، کار)
پشتیبانی از چند شماره تلفن
قابلیت جستجو
حذف نرم (Soft Delete)
=======
مرحله دوم
شناسایی موجودیت‌ها (Entities)
مخاطب

اطلاعات هر فرد

contacts
گروه

دسته‌بندی مخاطبین

groups
شماره تلفن

شماره‌های هر مخاطب

phones
روابط:

groups → contacts: یک به چند

contacts → phones: یک به چند
=======
جدول اول
طراحی جدول groups
SQL
CREATE TABLE groups (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    description VARCHAR(255),
    color VARCHAR(7) DEFAULT '#3B82F6',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 
  COLLATE=utf8mb4_persian_ci;
id

شناسه یکتای گروه

name

نام گروه (خانواده، دوستان، ...)

description

توضیحات اختیاری

color

رنگ نمایشی (کد HEX)
=======
داده‌های اولیه
افزودن گروه‌های پیش‌فرض
SQL
INSERT INTO groups (name, description, color) VALUES
('خانواده', 'اعضای خانواده و بستگان', '#EF4444'),
('دوستان', 'دوستان و آشنایان', '#22C55E'),
('همکاران', 'همکاران محل کار', '#3B82F6'),
('مشتریان', 'مشتریان و طرف‌های تجاری', '#F59E0B');

خانواده

اعضای خانواده

دوستان

دوستان و آشنایان

همکاران

همکاران محل کار

مشتریان

طرف‌های تجاری
=======
جدول اصلی
طراحی جدول contacts
SQL
CREATE TABLE contacts (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(255),
    address TEXT,
    notes TEXT,
    birthday DATE,
    group_id INT UNSIGNED,
    is_favorite TINYINT(1) DEFAULT 0,
    is_active TINYINT(1) DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP 
               ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (group_id) REFERENCES groups(id)
        ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 
  COLLATE=utf8mb4_persian_ci;

 توجه کنید: group_id کلید خارجی است که به جدول groups اشاره می‌کند.
=======
توضیحات
توضیح ستون‌های contacts
ستون	نوع	دلیل انتخاب
first_name	VARCHAR(50)	نام معمولاً کوتاه است
email	VARCHAR(255)	استاندارد برای ایمیل
address	TEXT	آدرس می‌تواند طولانی باشد
birthday	DATE	فقط تاریخ، بدون ساعت
group_id	INT UNSIGNED	رابطه با جدول groups
is_favorite	TINYINT(1)	Boolean برای علاقه‌مندی
is_active	TINYINT(1)	Soft Delete
=======
ON DELETE
رفتار هنگام حذف رکورد والد
گزینه	رفتار
RESTRICT	اجازه حذف نمی‌دهد (پیش‌فرض)
CASCADE	فرزندان هم حذف می‌شوند
SET NULL	فیلد به NULL تغییر می‌کند
SET DEFAULT	فیلد به مقدار پیش‌فرض برمی‌گردد
در این پروژه:
ON DELETE SET NULL

دلیل: اگر گروه حذف شود، مخاطبین بدون گروه می‌مانند ولی حذف نمی‌شوند.
=======
جدول سوم
طراحی جدول phones
SQL
CREATE TABLE phones (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    contact_id INT UNSIGNED NOT NULL,
    phone_number VARCHAR(15) NOT NULL,
    phone_type ENUM('mobile', 'home', 'work', 'other') 
               DEFAULT 'mobile',
    is_primary TINYINT(1) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (contact_id) REFERENCES contacts(id)
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 
  COLLATE=utf8mb4_persian_ci;
ON DELETE CASCADE

اگر مخاطب حذف شود، شماره‌هایش هم حذف می‌شوند.
=======
نوع داده ENUM
ENUM — مقادیر از پیش تعریف‌شده

ENUM نوع داده‌ای است که فقط مقادیر از پیش تعریف‌شده را می‌پذیرد.

جلوگیری از داده نامعتبر

صرفه‌جویی در حافظه

خوانایی بیشتر

phone_type ENUM('mobile', 'home', 'work', 'other')
 mobile

موبایل

 home

منزل

 work

محل کار

 other

سایر
=======
بهینه‌سازی
ایجاد ایندکس‌های بهینه‌سازی
SQL
-- ایندکس روی نام برای جستجو
CREATE INDEX idx_contacts_name 
    ON contacts(first_name, last_name);

-- ایندکس روی ایمیل برای جستجوی یکتا
CREATE UNIQUE INDEX idx_contacts_email 
    ON contacts(email);

-- ایندکس روی شماره تلفن
CREATE INDEX idx_phones_number 
    ON phones(phone_number);

 ایندکس ترکیبی روی first_name و last_name، جستجوی نام کامل را سریع می‌کند.
=======
نمودار ERD
نمای کلی روابط بین جداول
groups

 id (PK)

name

description

color

created_at

→
contacts

 id (PK)

first_name

last_name

 group_id (FK)

email, ...

→
phones

 id (PK)

 contact_id (FK)

phone_number

phone_type

is_primary

groups → contacts: یک به چند

contacts → phones: یک به چند
=======
داده‌های نمونه
افزودن مخاطبین تست
SQL
INSERT INTO contacts 
(first_name, last_name, email, group_id, is_favorite) 
VALUES
('علی', 'احمدی', 'ali@example.com', 1, 1),
('مریم', 'رضایی', 'maryam@example.com', 2, 0),
('رضا', 'محمدی', 'reza@example.com', 3, 1),
('زهرا', 'کریمی', 'zahra@example.com', 1, 0),
('امیر', 'حسینی', 'amir@example.com', 4, 0);

علی احمدی 

خانواده

مریم رضایی

دوستان

رضا محمدی 

همکاران
=======
شماره تلفن‌ها
افزودن شماره تلفن برای مخاطبین
SQL
INSERT INTO phones 
(contact_id, phone_number, phone_type, is_primary) 
VALUES
(1, '09121234567', 'mobile', 1),
(1, '02112345678', 'home', 0),
(2, '09351234567', 'mobile', 1),
(3, '09131234567', 'mobile', 1),
(3, '03112345678', 'work', 0),
(4, '09361234567', 'mobile', 1),
(5, '09151234567', 'mobile', 1),
(5, '05112345678', 'work', 0);
نکته:
علی، رضا و امیر دو شماره دارند
مریم و زهرا یک شماره دارند
=======
تست روابط
بررسی صحت روابط با کوئری
SQL
SELECT 
    c.first_name,
    c.last_name,
    g.name AS group_name,
    p.phone_number,
    p.phone_type
FROM contacts c
LEFT JOIN groups g ON c.group_id = g.id
LEFT JOIN phones p ON p.contact_id = c.id
ORDER BY c.first_name;
خروجی نمونه:
first_name	last_name	group_name	phone_number	phone_type
امیر	حسینی	مشتریان	09151234567	mobile
امیر	حسینی	مشتریان	05112345678	work
...	...	...	...	...
=======
اسکریپت کامل
فایل SQL کامل پروژه

contacts_db.sql

فایل SQL کامل پروژه

SQL
-- ایجاد دیتابیس
CREATE DATABASE IF NOT EXISTS contacts_db
CHARACTER SET utf8mb4 
COLLATE utf8mb4_persian_ci;

USE contacts_db;

-- ایجاد جداول
-- (کدهای قبلی)

-- داده‌های اولیه
-- (INSERT های قبلی)

 این فایل را می‌توان در phpMyAdmin با Import وارد کرد تا کل دیتابیس یکجا ایجاد شود.
=======
نکات حرفه‌ای
آنچه این پروژه را حرفه‌ای می‌سازد
۱
نام‌گذاری یکپارچه

جداول جمع (contacts نه contact)

۲
Soft Delete

استفاده از is_active به جای حذف واقعی

۳
Timestamps

created_at و updated_at در همه جداول

۴
Foreign Keys

تعریف صریح روابط

۵
Indexing

ایندکس روی فیلدهای پرجستجو

۶
ENUM

برای مقادیر محدود و مشخص

۷
UTF8MB4

پشتیبانی کامل از فارسی و emoji
=======
جمع‌بندی
آنچه در این پروژه انجام شد
تحلیل نیازمندی
شناسایی موجودیت‌ها
طراحی جدول groups
طراحی جدول contacts
طراحی جدول phones
تعریف روابط
ایجاد ایندکس
داده‌های نمونه
تست روابط
مهارت‌های تثبیت‌شده:

طراحی جدول، انتخاب نوع داده، تعریف کلید خارجی، ON DELETE، ENUM، ایندکس
=======
پیش‌نمایش
جلسه بعد: تمرین طراحی جدول محصولات

در جلسه آینده، به صورت مستقل دیتابیس یک فروشگاه ساده طراحی خواهید کرد.
این تمرین، مهارت‌های این جلسه را تثبیت می‌کند.

طراحی جدول products
طراحی جدول categories
تعریف رابطه بین آن‌ها
افزودن داده‌های نمونه

تمرین مستقل، بهترین راه تسلط بر طراحی دیتابیس است.
=======
امروز اولین دیتابیس واقعی طراحی شد!

سیستم مدیریت مخاطبین، نمونه‌ای از پروژه‌های روزمره توسعه‌دهندگان است.
طراحی دیتابیس یک هنر است.
با تمرین و تجربه، این هنر به مهارتی تبدیل می‌شود
که در هر پروژه‌ای کاربرد دارد.

«یک طراحی خوب دیتابیس، سال‌ها بدون تغییر کار می‌کند.
یک طراحی بد، هر هفته نیاز به تعمیر دارد.»
=======
