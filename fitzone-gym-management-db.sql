-- Aseel Mohammad Zreigat
-- aseel.zreigat@gmail.com




-- =====================================================================
-- PHASE 1: NORMALIZATION  
-- =====================================================================
-- Imagine an initial UNNORMALIZED TABLE combining member + session +
-- class + trainer + rating data all together, for example:
--
-- member_name | member_email | session_date | class_name | trainer_name
--    | trainer_email | ratings

-- "Aseel Zreigat" | "aseel.zreigat@gmail.com" | 2024-06-01 | "Vinyasa Flow"
--    | "Ahmad Khalil" | "ahmad.khalil@gmail.com" | "5,4,5"
--
-- Problems with this design:
-- 1. DATA DUPLICATION: trainer name/email is repeated on every row
--    where that trainer appears (once per session per booking).

-- 2. UPDATE ANOMALIES: if a trainer changes their email, every single
--    row that references them must be updated  miss one and the data
--    becomes inconsistent.

-- 3. INSERTION ANOMALIES: cannot add a new trainer who has no sessions
--    yet, because a trainer only "exists" inside a booking row.

-- 4. DELETION ANOMALIES: deleting a member's only booking also deletes
--    all knowledge that the member ever existed.

-- 5. REPEATING / MULTI-VALUED COLUMN: the "ratings" column above holds
--    multiple values in one cell ("5,4,5"), which violates 1NF and
--    makes aggregation (AVG, MAX, MIN) practically impossible.
--
-- Solution: split into 6 normalized tables (members, trainers,
-- categories, classes, sessions, bookings) connected by foreign keys,
-- which is exactly what Phase 2 builds below.
-- =====================================================================


------------------------------------------------------------------------------------------------------------------------------------

-- =====================================================================
-- PHASE 2: Create the Database and Tables (DDL)  
-- ===================================================================== 
-- ---------------------------------------------------------------------
-- Table: categories
-- ---------------------------------------------------------------------
CREATE TABLE categories (
    category_id   INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL UNIQUE
);
 
-- ---------------------------------------------------------------------
-- Table: trainers  (self-referencing FK: mentor_id -> trainers.trainer_id)
-- ---------------------------------------------------------------------
CREATE TABLE trainers (
    trainer_id       INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name       VARCHAR(50)  NOT NULL,
    last_name        VARCHAR(50)  NOT NULL,
    email            VARCHAR(100) NOT NULL UNIQUE,
    phone            VARCHAR(15),
    years_experience INT DEFAULT 0,
    mentor_id        INT NULL REFERENCES trainers(trainer_id)   -- null قصدي هون انه وجود المشرف اختياري لانه في بعض المدربين ممكن ما يكون في الهم مشرف زي المشرفين القدام او الجداد الي لسا ما تعين الهم مشرف
);
 
-- ---------------------------------------------------------------------
-- Table: members  (address fields folded in directly - 1:1 relationship)
-- ---------------------------------------------------------------------
CREATE TABLE members (
    member_id   INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name  VARCHAR(50)  NOT NULL,
    last_name   VARCHAR(50)  NOT NULL,
    email       VARCHAR(100) NOT NULL UNIQUE,
    phone       VARCHAR(15),
    street      VARCHAR(100),
    city        VARCHAR(50),
    country     VARCHAR(50),
    join_date   DATE NOT NULL DEFAULT CURRENT_DATE,
    status      VARCHAR(10) DEFAULT 'active' CHECK (status IN ('active','inactive'))
);
ALTER TABLE members 
ADD COLUMN loyalty_points INT DEFAULT 0; 


-- ---------------------------------------------------------------------
-- Table: classes  (each class belongs to exactly one category)
-- ---------------------------------------------------------------------
CREATE TABLE classes (
    class_id    INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    class_name  VARCHAR(100) NOT NULL,
    category_id INT NOT NULL REFERENCES categories(category_id)
);
 
-- ---------------------------------------------------------------------
-- Table: sessions  (each session belongs to one class, one trainer)
-- ---------------------------------------------------------------------
CREATE TABLE sessions (
    session_id   INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    class_id     INT NOT NULL REFERENCES classes(class_id),
    trainer_id   INT NOT NULL REFERENCES trainers(trainer_id),
    session_date DATE NOT NULL,
    start_time   TIME NOT NULL,
    end_time     TIME NOT NULL,
    room         VARCHAR(20)
);
 
-- ---------------------------------------------------------------------
-- Table: bookings  (resolves M:N between members and sessions,
-- also stores the rating/comment feedback for that booking)
-- ---------------------------------------------------------------------
CREATE TABLE bookings (
    booking_id   INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    member_id    INT NOT NULL REFERENCES members(member_id),
    session_id   INT NOT NULL REFERENCES sessions(session_id),
    booking_date DATE DEFAULT CURRENT_DATE,
    rating       INT CHECK (rating BETWEEN 1 AND 5),
    comment      VARCHAR(255)
);
-------------------------------------------------------------------------------------------------------------------------

-- =====================================================================
-- PHASE 3: INSERT DATA
-- =====================================================================

INSERT INTO categories (category_name) VALUES
('Yoga'),('Cardio'),('Weightlifting'),('Boxing'),('Pilates');         
SELECT * FROM categories; -- Just to test my insert 

INSERT INTO trainers (first_name, last_name, email, phone, years_experience, mentor_id) VALUES
('Ahmad',  'Khalil',  'ahmad.khalil@gmail.com',  '0791234567', 10, NULL), -- senior, no mentor
('Sara',   'Nasser',  'sara.nasser@gmail.com',   '0791234568', 3,  1),    -- mentored by Ahmad
('Omar',   'Yousef',  'omar.yousef@gmail.com',   '0791234569', 5,  NULL), 
('Lina',   'Fares',   'lina.fares@gmail.com',    '0791234570', 7,  NULL), 
('Khaled', 'Mansour', 'khaled.mansour@gmail.com','0791234571', 2,  3),    -- mentored by Omar
('Rana',   'Saleh',   'rana.saleh@gmail.com',    '0791234572', 4,  NULL); 
SELECT * FROM trainers; 

INSERT INTO members (first_name, last_name, email, phone, street, city, country, join_date, status, loyalty_points) VALUES
('Mona',   'Saleh',  'mona.saleh@gmail.com',   '0779272295', 'Al-Madina St 12',  'Amman',  'Jordan', '2024-01-10', 'active',   120),
('Tariq',  'Hasan',  'tariq.hasan@gmail.com',  '0779899910', 'Rainbow St 5',     'Amman',  'Jordan', '2024-02-15', 'active',   80),
('Huda',   'Ali',    'huda.ali@gmail.com',     '0777160085', 'King Talal St 3',  'Zarqa',  'Jordan', '2024-01-20', 'active',   60),
('Samer',  'Nabil',  'samer.nabil@gmail.com',  '0777771234', 'Al-Hashimi St 8',  'Irbid',  'Jordan', '2024-03-05', 'active',   40),
('Dana',   'Kareem', 'dana.kareem@gmail.com',  '0772222225', 'Wasfi Al-Tal St 2','Amman',  'Jordan', '2024-02-01', 'active',   95),
('Fadi',   'Sami',   'fadi.sami@gmail.com',    '077654326', 'University St 9',  'Amman',  'Jordan', '2024-04-10', 'inactive', 10),
('Nour',   'Adel',   'nour.adel@gmail.com',    '0771111117', 'Corniche St 1',    'Aqaba',  'Jordan', '2024-01-25', 'active',   70),
('Rami',   'Zaid',   'rami.zaid@gmail.com',    '0779876543', 'Al-Zarqa Main St', 'Zarqa',  'Jordan', '2024-05-01', 'active',   30),
('Layla',  'Fahd',   'layla.fahd@gmail.com',   '0770909229', 'Prince Hassan St', 'Amman',  'Jordan', '2024-03-15', 'active',   55),
('Kareem', 'Basim',  'kareem.basim@gmail.com', '0771234520', 'Al-Baraha St 6',   'Irbid',  'Jordan', '2024-02-20', 'active',   45),
('Yara',   'Odeh',   'yara.odeh@gmail.com',    '0771111121', 'Sport City St',    'Amman',  'Jordan', '2024-05-20', 'active',   0);   -- zero bookings
SELECT * FROM members;

INSERT INTO classes (class_name, category_id) VALUES
('Vinyasa Flow', 1),       -- Yoga
('Hatha Yoga', 1),         -- Yoga
('Yin Yoga', 1),           -- Yoga
('HIIT Cardio', 2),        -- Cardio
('Cardio Blast', 2),       -- Cardio
('Cycling Cardio', 2),     -- Cardio
('Powerlifting Basics', 3),-- Weightlifting
('Olympic Lifting', 3),    -- Weightlifting
('Boxing Fundamentals',4), -- Boxing
('Kickboxing', 4);         -- Boxing
SELECT * FROM classes; 

INSERT INTO sessions (class_id, trainer_id, session_date, start_time, end_time, room) VALUES
(1,  1, '2024-06-01', '08:00', '09:00', 'Room A'),  
(1,  2, '2024-06-15', '08:00', '09:00', 'Room A'),  
(2,  3, '2024-06-02', '09:00', '10:00', 'Room A'),  
(2,  1, '2024-06-16', '09:00', '10:00', 'Room A'),  
(3,  4, '2024-06-03', '10:00', '11:00', 'Room B'),  
(3,  2, '2024-06-17', '10:00', '11:00', 'Room B'),  
(4,  5, '2024-06-04', '17:00', '18:00', 'Room C'),  
(4,  3, '2024-06-18', '17:00', '18:00', 'Room C'),  
(5,  2, '2024-06-05', '18:00', '19:00', 'Room C'),  
(5,  4, '2024-06-19', '18:00', '19:00', 'Room C'),  
(6,  6, '2024-06-06', '07:00', '08:00', 'Room D'),  
(6,  1, '2024-06-20', '07:00', '08:00', 'Room D'),  
(7,  3, '2024-06-07', '16:00', '17:00', 'Room E'),  
(7,  5, '2024-06-21', '16:00', '17:00', 'Room E'),  
(8,  4, '2024-06-08', '15:00', '16:00', 'Room E'),  
(8,  6, '2024-06-22', '15:00', '16:00', 'Room E'),  
(9,  1, '2024-06-09', '19:00', '20:00', 'Room F'),  
(9,  2, '2024-06-23', '19:00', '20:00', 'Room F'),  
(10, 5, '2024-06-10', '20:00', '21:00', 'Room F'),  
(10, 3, '2024-06-24', '20:00', '21:00', 'Room F'),  
(1,  6, '2024-06-25', '08:00', '09:00', 'Room A'),  
(5,  1, '2024-06-26', '18:00', '19:00', 'Room C');  
SELECT * FROM sessions; 

INSERT INTO bookings (member_id, session_id, booking_date, rating, comment) VALUES
(1,  1,  '2024-06-01', 5,    'Great session!'),
(1,  9,  '2024-06-03', 4,    'Enjoyed it'),
(2,  2,  '2024-06-01', 5,    'Loved the energy'),
(2,  9,  '2024-06-05', NULL, NULL),                 -- upcoming, not rated yet
(3,  3,  '2024-06-02', 4,    'Good pace'),
(3,  11, '2024-06-07', 3,    'Okay'),
(4,  4,  '2024-06-02', 5,    'Excellent trainer'),
(4,  13, '2024-06-08', NULL, NULL),
(5,  6,  '2024-06-03', 4,    'Nice class'),
(5,  17, '2024-06-09', 5,    'Best yoga class'),
(6,  7,  '2024-06-04', 2,    'Too intense for me'),
(6,  14, '2024-06-10', NULL, NULL),
(7,  8,  '2024-06-04', 5,    'Amazing coach'),
(7,  19, '2024-06-11', 4,    'Solid workout'),
(8,  10, '2024-06-05', 3,    'Average'),
(8,  15, '2024-06-12', 5,    'Really good'),
(9,  12, '2024-06-05', 4,    'Fun session'),
(9,  16, '2024-06-13', 5,    'Loved it'),
(10, 18, '2024-06-06', NULL, NULL),
(10, 20, '2024-06-14', 4,    'Great instructor'),
(1,  21, '2024-06-25', 5,    'Awesome extra session'),
(2,  22, '2024-06-26', NULL, NULL),
(3,  1,  '2024-06-16', NULL, 'dummy test booking to delete');   -- هاي رح نستخدمها شوي لتحت
SELECT * FROM bookings;


-- =========================================
ALTER TABLE members 
ADD COLUMN loyalty_points INT DEFAULT 0; 
-- =========================================
-- =========================================
ALTER TABLE members 
ALTER COLUMN phone TYPE VARCHAR(20);
-- =========================================
-- =========================================
TRUNCATE TABLE bookings RESTART IDENTITY CASCADE;
-- ========================================= 
-- Re-insert the bookings data (identical to above, ids now start at 1 again)
INSERT INTO bookings (member_id, session_id, booking_date, rating, comment) VALUES
(1,  1,  '2024-06-01', 5,    'Great session!'),
(1,  9,  '2024-06-03', 4,    'Enjoyed it'),
(2,  2,  '2024-06-01', 5,    'Loved the energy'),
(2,  9,  '2024-06-05', NULL, NULL),                 -- upcoming, not rated yet
(3,  3,  '2024-06-02', 4,    'Good pace'),
(3,  11, '2024-06-07', 3,    'Okay'),
(4,  4,  '2024-06-02', 5,    'Excellent trainer'),
(4,  13, '2024-06-08', NULL, NULL),
(5,  6,  '2024-06-03', 4,    'Nice class'),
(5,  17, '2024-06-09', 5,    'Best yoga class'),
(6,  7,  '2024-06-04', 2,    'Too intense for me'),
(6,  14, '2024-06-10', NULL, NULL),
(7,  8,  '2024-06-04', 5,    'Amazing coach'),
(7,  19, '2024-06-11', 4,    'Solid workout'),
(8,  10, '2024-06-05', 3,    'Average'),
(8,  15, '2024-06-12', 5,    'Really good'),
(9,  12, '2024-06-05', 4,    'Fun session'),
(9,  16, '2024-06-13', 5,    'Loved it'),
(10, 18, '2024-06-06', NULL, NULL),
(10, 20, '2024-06-14', 4,    'Great instructor'),
(1,  21, '2024-06-25', 5,    'Awesome extra session'),
(2,  22, '2024-06-26', NULL, NULL),
(3,  1,  '2024-06-16', NULL, 'dummy test booking to delete');  



------------------------------------------------------------------------------------------------------------------------------------

-- =====================================================================
-- PHASE 4: SQL FUNDAMENTALS & DML
-- =====================================================================  
 
-- all members ordered by join date ascending, alias full name with AS
SELECT first_name || ' ' || last_name AS full_name, email
FROM members ORDER BY join_date ASC;
 
-- distinct cities in members
SELECT DISTINCT city FROM members;
 
-- only active members
SELECT * FROM members WHERE status = 'active';
 
-- UPDATE a trainer's years of experience, return the updated row
UPDATE trainers SET years_experience = years_experience + 1
WHERE trainer_id = 3 RETURNING *;
-- RETURNING * بتغني عن الجملة الي تحت 
SELECT * FROM trainers WHERE trainer_id = 3;

-- هاد الأمر بيعدل بيانات مدرب معيّن بقاعدة البيانات:
-- (UPDATE trainers): بنحكي للنظام عدّل على جدول المدربين.
-- (SET years_experience = years_experience + 1): خذ سنوات الخبرة الحالية وزيد عليها سنة وحدة.
-- (WHERE trainer_id = 3): شرطنا إنه التعديل يصير بس على المدرب اللي رقمه 3 (عشان ما يتعدل الكل بالغلط ويخرب الجدول لانه الكل بصير اله نفس التعديل واحنا ما بدنا هيك).
-- (RETURNING *):  هاي عشان النظام يرجع يعرضلنا صف المدرب رقم 3 بعد التعديل عَالشاشة دغري عشان نتأكد إنها زبطت.
-- * قصدي هون كل الاعمده ما حددت عمود معين
 
-- DELETE the dummy booking, return the deleted row
DELETE FROM bookings WHERE comment = 'dummy test booking to delete' RETURNING *;

-- =====================================================================
-- PHASE 5: SECURITY & ADMINISTRATION (DCL)
-- =====================================================================

-- Read-only user can connect + SELECT on all public tables
CREATE USER readonly_user WITH PASSWORD 'Aseel1234*';
GRANT CONNECT ON DATABASE fitzone_db TO readonly_user;
GRANT USAGE ON SCHEMA public TO readonly_user;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO readonly_user;
-- so future new tables automatically grant SELECT to readonly_user too
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT ON TABLES TO readonly_user;
 
-- Operations manager user: can view, add, and update records
CREATE USER manager_user WITH PASSWORD '*4321leesA';
GRANT CONNECT ON DATABASE fitzone_db TO manager_user;
GRANT USAGE ON SCHEMA public TO manager_user;
GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA public TO manager_user;
 
-- Revoke UPDATE permission from manager_user on all tables
REVOKE UPDATE ON ALL TABLES IN SCHEMA public FROM manager_user;

-- Short write-up: a real DBA scenario
-- In our gym system, as a DBA, I had to manage users and permissions. 
-- For example, when a new employee joins the front desk, I give them 
-- a manager account so they can add bookings and update member info easily. 
-- But later on, when the company launches a new mobile app or website that 
-- handles all these actions through a backend API, I revoke the direct 
-- update and insert permissions from their accounts for security reasons, 
-- so everything goes through the app's validation. 
-- At the same time, we give the marketing team a read-only account 
-- so they can pull reports (like loyalty points per city) without 
-- accidentally messing up or deleting any live data in the database.

-----------------------------------------------------------------------------------------------------------------------------------


-- =====================================================================
-- PHASE 7: JOINS
-- =====================================================================
 
-- every session with its class name and the trainer's name
SELECT s.session_id, c.class_name, t.first_name || ' ' || t.last_name AS trainer_name, s.session_date
FROM sessions s INNER JOIN classes c  ON s.class_id = c.class_id INNER JOIN trainers t ON s.trainer_id = t.trainer_id;
 
-- all members with booking count, including members with zero bookings
SELECT
    m.member_id,
    m.first_name || ' ' || m.last_name AS member_name,
    COUNT(b.booking_id) AS booking_count
FROM members m LEFT JOIN bookings b ON m.member_id = b.member_id
GROUP BY m.member_id, m.first_name, m.last_name
ORDER BY m.member_id;
 

-- all sessions even if they have no bookings
SELECT s.session_id, s.session_date, b.booking_id
FROM sessions s LEFT JOIN bookings b ON s.session_id = b.session_id
ORDER BY s.session_id;
 
-- all categories with all classes, including the category with 0 classes
SELECT cat.category_name, cl.class_name
FROM categories cat LEFT JOIN classes cl ON cat.category_id = cl.category_id
ORDER BY cat.category_name;
 
-- each trainer with their Mentor's name (if any)
SELECT t.first_name || ' ' || t.last_name AS trainer, mt.first_name || ' ' || mt.last_name AS mentor
FROM trainers t LEFT JOIN trainers mt ON t.mentor_id = mt.trainer_id;
 
 
-- =====================================================================
-- AGGREGATION, GROUPING & SUBQUERIES
-- =====================================================================
 
-- number of bookings per member
SELECT member_id, COUNT(*) AS total_bookings
FROM bookings
GROUP BY member_id
ORDER BY member_id;
 
-- average rating per trainer
SELECT
    t.trainer_id,
    t.first_name || ' ' || t.last_name AS trainer_name,
    ROUND(AVG(b.rating), 2) AS avg_rating -- هون استخدمت الراوند  لانه بالبدايه كان يطلع معي ارقام كتير بعد الفاصلة وبهاي الطريقة خليت بس رقمين 
FROM trainers t JOIN sessions s ON t.trainer_id = s.trainer_id
JOIN bookings b ON s.session_id = b.session_id
WHERE b.rating IS NOT NULL  -- هون استثنيت الصفوف الي الريتنق فيها نل يعني الحجوزات الي لسا ما تقيمت واصلا الافاريج بستثني النل حتى لو ما حطيتها 
GROUP BY t.trainer_id, t.first_name, t.last_name
ORDER BY avg_rating DESC;

 
-- highest and lowest rating for each class
SELECT c.class_id, c.class_name, MAX(b.rating) AS highest_rating, MIN(b.rating) AS lowest_rating
FROM classes c JOIN sessions s ON c.class_id = s.class_id
JOIN bookings b ON s.session_id = b.session_id
WHERE b.rating IS NOT NULL
GROUP BY c.class_id, c.class_name
ORDER BY c.class_id;
 
--total loyalty_points across all members, grouped by city
SELECT city, SUM(loyalty_points) AS total_points
FROM members
GROUP BY city
ORDER BY total_points DESC;
 
-- categories with more than two classes 
SELECT cat.category_name, COUNT(cl.class_id) AS class_count
FROM categories cat JOIN classes cl ON cat.category_id = cl.category_id
GROUP BY cat.category_name
HAVING COUNT(cl.class_id) > 2;
 
-- members who have never made a booking 
SELECT m.*    
FROM members m
WHERE NOT EXISTS ( SELECT * FROM bookings b WHERE b.member_id = m.member_id
);
 
-- trainers whose average rating is above the overall average rating
SELECT trainer_id, trainer_name, avg_rating
FROM (
    SELECT t.trainer_id, t.first_name AS trainer_name, ROUND(AVG(b.rating), 2) AS avg_rating
    FROM trainers t
    JOIN sessions s ON t.trainer_id = s.trainer_id
    JOIN bookings b ON s.session_id = b.session_id
    WHERE b.rating IS NOT NULL
    GROUP BY t.trainer_id, t.first_name
) trainer_avg
WHERE avg_rating > (
    SELECT AVG(rating) FROM bookings WHERE rating IS NOT NULL
);



-- ==============================================================
-- تفسير بسيط لانه السؤال شوي معقد وصعب :(
SELECT t.trainer_id, t.first_name AS trainer_name, ROUND(AVG(b.rating), 2) AS avg_rating
FROM trainers t
JOIN sessions s ON t.trainer_id = s.trainer_id
JOIN bookings b ON s.session_id = b.session_id
WHERE b.rating IS NOT NULL
GROUP BY t.trainer_id, t.first_name
-- هاد جزء مستقل بذاته، لو شغّلته لحاله كان رح يرجعلي جدول كامل كل مدرب مع متوسط تقييمه

FROM (
    ...الاستعلام الداخلي كله...
) trainer_avg

-- هون نتيجة الاستعلام حطيتها بجدول مؤقت 

WHERE avg_rating > (
    SELECT AVG(rating) FROM bookings WHERE rating IS NOT NULL
)
-- هاد السبكويري مختلف تماماً عن الأول هو بيحسب رقم واحد بس متوسط كل
--التقييمات المعطاة بكل الجدول، بلا أي تجميع حسب مدرب. يعني لو عندك 100
--تقييم بكل الأنظمة هاد بيحسبلك متوسطهم كلهم سوا (مثلاً 4.1)، وهاد الرقم بيصير معيار المقارنة.

SELECT trainer_id, trainer_name, avg_rating
FROM ( ... ) trainer_avg
WHERE avg_rating > ( ... )

-- من الجدول المؤقت الي عملناه يلي فيه متوسط كل مدرب اختار بس الصفوف الي الافاريج ريتنق فيها اكبر من الي حسبناه بالسبكويري الثانية

-- =====================================================================
-- PHASE 8: INDEXING
-- =====================================================================

-- Index to speed up searching members by email
CREATE INDEX idx_members_email ON members(email);

-- Index to speed up identifying sessions inside bookings
CREATE INDEX idx_bookings_session_id ON bookings(session_id);

-- Drop one of the indexes as a test
DROP INDEX idx_bookings_session_id;
--==================================================================================================================
--==================================================================================================================































-- ================================================
-- Aseel Mohammad Zreigat
-- aseel.zreigat@gmail.com

-- =====================================================================
-- FitZone Gym Management System - PL/pgSQL Assignment
-- =====================================================================


ALTER TABLE members
    ADD COLUMN IF NOT EXISTS loyalty_level INT NOT NULL DEFAULT 1
    CHECK (loyalty_level BETWEEN 1 AND 5);
	

SELECT member_id, COUNT(*) AS booking_count 
FROM bookings 
GROUP BY member_id;
-- ما الها علاقة بالاسئلة بس بفيز 6 اكتشفت انه ما في عندي ممبيرز عدد الحجوزات اكتر من 3 فاضطريت اعدل على الجدول عشان يناسب المطلوب بالسؤال

SELECT * FROM bookings;
-- هون بس ضفت حجوزات للميبير 2 عشان يكون عنده اكتر من 3 حجوزات
INSERT INTO bookings (member_id, session_id, booking_date, rating, comment) VALUES 
(2, 1, CURRENT_DATE, NULL, NULL),
(2, 2, CURRENT_DATE, NULL, NULL);

-- ---------------------------------------------------------------------
-- PHASE 1: BLOCKS & VARIABLES
-- ---------------------------------------------------------------------

 
DO $$
DECLARE
    v_email          members.email%TYPE;  
    v_member_id      members.member_id%TYPE;
    v_total_bookings INT;
BEGIN
    -- Get the email of the member with the lowest member_id
    SELECT member_id, email INTO v_member_id, v_email FROM members
    ORDER BY member_id ASC LIMIT 1; -- هون انا رتبت كل الميمبيرز تصاعديا ومجرد ما ترتب الجدول رح يون اصغر رقم موجود في اول سطر والليميت يعني خذ السطر الاول وتجاهل باقي الجدول
 
    RAISE NOTICE 'Lowest member_id is % with email %', v_member_id, v_email;
 
    -- Count that member's total bookings
    SELECT COUNT(*) INTO v_total_bookings FROM bookings
    WHERE member_id = v_member_id;
 
    RAISE NOTICE 'Member % (email: %) has % total bookings.',
        v_member_id, v_email, v_total_bookings;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE NOTICE 'No members exist in the members table.';
    WHEN OTHERS THEN
        RAISE NOTICE 'Unexpected error: %', SQLERRM;
END $$;
 
-- The difference between a plain SQL SELECT and a PL/pgSQL block:
-- A standard SQL SELECT statement simply returns a result set to the client and cannot store intermediate values, handle branching conditions,
-- or execute multiple dependent steps in a single execution.
-- Using a PL/pgSQL block gives us real procedural control, 
-- allowing us to store query results into variables using SELECT INTO,
-- reuse those variables in subsequent queries, manage errors, and implement loops or conditions.


-- ---------------------------------------------------------------------
-- PHASE 2: CONTROL FLOW & LOOPS
-- ---------------------------------------------------------------------


-- IF / ELSIF / ELSE on a member's status
DO $$
DECLARE
    v_status      members.status%TYPE;
    v_member_id   INT := 6; -- مثلا هون اخترت العضو رقم 6 
BEGIN
    SELECT status INTO v_status FROM members WHERE member_id = v_member_id;
 
    IF v_status = 'active' THEN
        RAISE NOTICE 'Member % is active and can book sessions.', v_member_id;
    ELSIF v_status = 'inactive' THEN
        RAISE NOTICE 'Member % is inactive and cannot book new sessions.', v_member_id;
    ELSE
        RAISE NOTICE 'Member % has an unrecognized status: %', v_member_id, v_status;
    END IF;
END $$;
 
-- FOR loop over classes belonging to one category
DO $$
DECLARE
    v_class       RECORD;
    v_category_id INT := 1; -- المفروض هون اني اجيب اسماء الكلاسات التابعة لكاتيقوري معينه والواحد انا قصدي اليوقا حسب قاعدة البيانات الي عملتها المره الماضية  
BEGIN
    FOR v_class IN
        SELECT class_name FROM classes WHERE category_id = v_category_id
    LOOP
        RAISE NOTICE 'Class in this category: %', v_class.class_name;
    END LOOP;
END $$;
 
-- WHILE loop counting a trainer's sessions without COUNT()
DO $$
DECLARE
    v_trainer_id    INT := 1; -- مثال
    v_counter       INT := 0; -- عداد كل ما مرينا على سيشين بزيد واحد
    cur_sessions    REFCURSOR; -- بخزن نتيجة الكويري وبتحرك بين الصفوف صف صف
    v_dummy_id      INT; -- فاريابيل مؤقت بدي احفظ فيه قيمة السيشين اي دي لما نقرأه من الكيرسير في كل دوره
BEGIN
    OPEN cur_sessions FOR 
        SELECT session_id FROM sessions WHERE trainer_id = v_trainer_id;
    
    
    LOOP
        FETCH cur_sessions INTO v_dummy_id;
        EXIT WHEN NOT FOUND;
        v_counter := v_counter + 1;
    END LOOP;
    CLOSE cur_sessions;
    RAISE NOTICE 'Trainer % has led % sessions, counted with a WHILE loop using a cursor.',
        v_trainer_id, v_counter;
END $$;



-- ---------------------------------------------------------------------
-- PHASE 3: FUNCTIONS
-- ---------------------------------------------------------------------

-- get_member_full_name
CREATE OR REPLACE FUNCTION get_member_full_name(p_member_id INT)
RETURNS TEXT
LANGUAGE plpgsql
AS $$
DECLARE
    v_full_name TEXT;
BEGIN
    SELECT first_name || ' ' || last_name INTO v_full_name FROM members WHERE member_id = p_member_id;
 
    IF v_full_name IS NULL THEN
        RETURN 'Member not found';
    END IF;
 
    RETURN v_full_name;
END;
$$;
 
-- Sample call:
SELECT get_member_full_name(1);
 
-- get_average_rating_by_trainer
CREATE OR REPLACE FUNCTION get_average_rating_by_trainer(p_trainer_id INT)
RETURNS NUMERIC
LANGUAGE plpgsql
AS $$
DECLARE
    v_avg_rating NUMERIC;
BEGIN
    SELECT ROUND(AVG(b.rating), 2) INTO v_avg_rating 
	FROM sessions s JOIN bookings b ON b.session_id = s.session_id
    WHERE s.trainer_id = p_trainer_id
    AND b.rating IS NOT NULL;
 
    RETURN v_avg_rating; -- NULL if the trainer has no rated bookings yet
END;
$$;
 
-- Sample call:
SELECT get_average_rating_by_trainer(1);
 
-- calculate_loyalty_points
CREATE OR REPLACE FUNCTION calculate_loyalty_points(p_member_id INT)
RETURNS INT
LANGUAGE plpgsql
AS $$
DECLARE
    v_points INT;
BEGIN
    SELECT COUNT(*) INTO v_points FROM bookings WHERE member_id = p_member_id AND rating = 5;
    RETURN v_points;
END;
$$;
 
-- Sample call:
SELECT calculate_loyalty_points(1);


-- ---------------------------------------------------------------------
-- PHASE 4: PROCEDURES
-- ---------------------------------------------------------------------

-- add_new_booking
CREATE OR REPLACE PROCEDURE add_new_booking(p_member_id INT, p_session_id INT)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO bookings (member_id, session_id, booking_date, rating, comment)
    VALUES (p_member_id, p_session_id, CURRENT_DATE, NULL, NULL);
 
    RAISE NOTICE 'Booking created for member % on session %.', p_member_id, p_session_id;
END;
$$;
 
-- Sample call:
CALL add_new_booking(2, 3);
 
-- update_member_status
CREATE OR REPLACE PROCEDURE update_member_status(p_member_id INT, p_new_status VARCHAR)
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE members SET status = p_new_status WHERE member_id = p_member_id;
 
    IF NOT FOUND THEN
        RAISE NOTICE 'No member found with id %', p_member_id;
    ELSE
        RAISE NOTICE 'Member % status updated to %', p_member_id, p_new_status;
    END IF;
END;
$$;
 
-- Sample call:
CALL update_member_status(6, 'active');


-- ---------------------------------------------------------------------
-- PHASE 5: ERROR HANDLING + RECORD VARIABLES
-- ---------------------------------------------------------------------

-- RECORD variable inside a FOR loop
DO $$
DECLARE
    v_session RECORD;
    v_class_id  INT := 1;
BEGIN
    FOR v_session IN
        SELECT session_date, room, trainer_id FROM sessions WHERE class_id = v_class_id
    LOOP
        RAISE NOTICE 'Session date: % | Room: % | Trainer id: %',
            v_session.session_date, v_session.room, v_session.trainer_id;
    END LOOP;
END $$;
 
-- add_new_booking wrapped in BEGIN/EXCEPTION,
-- deliberately triggered with an invalid session_i
CREATE OR REPLACE PROCEDURE add_new_booking_safe(p_member_id INT, p_session_id INT)
LANGUAGE plpgsql
AS $$
BEGIN
    BEGIN -- هون عملت بلوك حماية فرعي، عشان لو صار إشي غلط ما يخرب الكود كله

        INSERT INTO bookings (member_id, session_id, booking_date, rating, comment)
        VALUES (p_member_id, p_session_id, CURRENT_DATE, NULL, NULL);
 
        RAISE NOTICE 'Booking created successfully for member % on session %.',
            p_member_id, p_session_id;
    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE NOTICE 'Could not create booking: session % (or member %) does not exist.',
                p_session_id, p_member_id;
        WHEN OTHERS THEN
            RAISE NOTICE 'Unexpected error while creating booking: %', SQLERRM;
    END;
END;
$$;
 
-- Deliberate error test: session_id 9999 does not exist in sessions
CALL add_new_booking_safe(2, 9999);


-- ---------------------------------------------------------------------
-- PHASE 6: PRACTICAL APPLICATIONS OF PL/pgSQL
-- ---------------------------------------------------------------------
-- get_member_by_email using a standard function returning a RECORD
CREATE OR REPLACE FUNCTION get_member_by_email(p_email VARCHAR)
RETURNS TABLE (member_id INT,full_name TEXT,status VARCHAR, message TEXT)
LANGUAGE plpgsql
AS $$
DECLARE
    v_member RECORD;
    v_message TEXT;
BEGIN

    SELECT m.member_id, (m.first_name || ' ' || m.last_name) AS f_name, m.status
    INTO v_member FROM members m WHERE m.email = p_email;

    IF NOT FOUND THEN
        member_id := NULL;
        full_name := NULL;
        status := NULL;
        message := 'No member found with email: ' || p_email;
        RETURN NEXT;
        RETURN;
    END IF;

	-- هون في حالة زبط الشرط وفعلا لقينا العضو الي بنبحث عنه عن طريق ايميله
    member_id := v_member.member_id;
    full_name := v_member.f_name;
    status := v_member.status;
    message := 'Member found successfully.';
    RETURN NEXT;
END;
$$;

-- Sample call:
SELECT * FROM get_member_by_email('mona.saleh@gmail.com');
SELECT * FROM get_member_by_email('test@gmail.com');


--is_valid_rating
CREATE OR REPLACE FUNCTION is_valid_rating(p_rating INT)
RETURNS BOOLEAN
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN p_rating IS NOT NULL AND p_rating BETWEEN 1 AND 5;
END;
$$;
 
-- Sample calls:
SELECT is_valid_rating(4);
SELECT is_valid_rating(9);
SELECT is_valid_rating(NULL);
 
--apply_loyalty_bonus 
CREATE OR REPLACE PROCEDURE apply_loyalty_bonus()
LANGUAGE plpgsql
AS $$
DECLARE
    v_member RECORD;
BEGIN
    FOR v_member IN
        SELECT m.member_id, COUNT(b.booking_id) AS booking_count
        FROM members m JOIN bookings b ON b.member_id = m.member_id
        GROUP BY m.member_id
        HAVING COUNT(b.booking_id) > 3
    LOOP
        UPDATE members SET loyalty_level = LEAST(loyalty_level + 1, 5)
        WHERE member_id = v_member.member_id;
        --  الهدف من الليست اني اقارن بين القيم واختار القيمة الاقل من بيناتهم على سبيل المثال العضو الي الوياليتي بوينت يساوي 3 زدنا عليه 1 بصير 4 الدالة بتقارن ال4 و ال5 و بتختار الاقل يعني بصير مستواه 4
        -- وين المشكلة بتصير لما يكون لما اللوياليتي بوينت تكون خمسة او اكثر فبزيد عليها واحد بتصير 6 والدالة بتقارن بين الخمسة والستة وبتختار الاقل لانه الحد الاقصى بالسؤال هو 5 
		RAISE NOTICE 'Member % had % bookings - loyalty level increased (capped at 5).',
            v_member.member_id, v_member.booking_count;
    END LOOP;
END;
$$;
 
-- Sample call:
CALL apply_loyalty_bonus();
 
-- available seats for a session 
CREATE OR REPLACE FUNCTION get_available_seats(p_session_id INT)
RETURNS INT
LANGUAGE plpgsql
AS $$
DECLARE
    c_room_capacity CONSTANT INT := 15; 
    v_booked_count  INT;  -- فاريابيل فاضي رح نخزن فيه عدد الاشخاص الي حجزوا في هاي الجلسة
BEGIN
    SELECT COUNT(*) INTO v_booked_count FROM bookings WHERE session_id = p_session_id;
 
    RETURN c_room_capacity - v_booked_count; -- سعة القاعة ناقص الحجوزات الفعلية
END;
$$;
 
-- Sample call:
SELECT get_available_seats(1);


-- =====================================================================
-- PART B - ADVANCED PL/pgSQL
-- =====================================================================
 
-- ---------------------------------------------------------------------
-- PHASE 7: NAMED EXCEPTION HANDLING
-- ---------------------------------------------------------------------
 
-- catch unique_violation on trainers.email
DO $$
BEGIN
    BEGIN
        INSERT INTO trainers (first_name, last_name, email, phone, years_experience, mentor_id)
        VALUES ('Test', 'Trainer', 'ahmad.khalil@fitzone.com', '0790000000', 1, NULL);
        -- this email already belongs to trainer_id 1 (Ahmad Khalil)
    EXCEPTION
        WHEN unique_violation THEN
            RAISE NOTICE 'Could not add trainer: this email is already registered.';
    END;
END $$;
 
-- catch foreign_key_violation on bookings.session_id
DO $$
BEGIN
    BEGIN
        INSERT INTO bookings (member_id, session_id, booking_date, rating, comment)
        VALUES (1, 9999, CURRENT_DATE, NULL, NULL); -- session_id 9999 does not exist
    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE NOTICE 'Could not add booking: the referenced session does not exist.';
    END;
END $$;
 
-- ---------------------------------------------------------------------
-- PHASE 8: ADDITIONAL PL/pgSQL PRACTICE
-- ---------------------------------------------------------------------
 
-- total members count via SELECT INTO
DO $$
DECLARE
    v_total_members INT;
BEGIN
    SELECT COUNT(*) INTO v_total_members FROM members;
    RAISE NOTICE 'Total number of members currently in the system: %', v_total_members;
END $$;
 
 
-- ---------------------------------------------------------------------
-- PHASE 9: TRIGGERS - VALIDATION & BUSINESS RULES
-- ---------------------------------------------------------------------
-- هاد البروسيجر غير مطلوب بالسؤال اضفته بهدف اختبار التريقر
CREATE OR REPLACE PROCEDURE add_new_booking(p_member_id INT, p_session_id INT)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO bookings (member_id, session_id, booking_date)
    VALUES (p_member_id, p_session_id, CURRENT_DATE);
END;
$$;  

-- Validation Trigger - prevent duplicate booking
CREATE OR REPLACE FUNCTION trg_prevent_duplicate_booking()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF EXISTS ( 
		SELECT * FROM bookings WHERE member_id = NEW.member_id 
		AND session_id = NEW.session_id ) THEN
        RAISE EXCEPTION 'Member % has already booked session %.', NEW.member_id, NEW.session_id;
    END IF;
 
    RETURN NEW;
END;
$$;
 
CREATE TRIGGER trg_no_duplicate_booking
BEFORE INSERT ON bookings
FOR EACH ROW
EXECUTE FUNCTION trg_prevent_duplicate_booking();
 
--Business Rule Trigger - prevent updating rating twice
CREATE OR REPLACE FUNCTION trg_prevent_rating_change()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF OLD.rating IS NOT NULL AND NEW.rating IS DISTINCT FROM OLD.rating THEN
        RAISE EXCEPTION 'Rating for booking % has already been submitted and cannot be changed.',
            OLD.booking_id;
    END IF;
 
    RETURN NEW;
END;
$$;
 
CREATE TRIGGER trg_no_rating_edit
BEFORE UPDATE ON bookings
FOR EACH ROW
EXECUTE FUNCTION trg_prevent_rating_change();
 
-- Test 
CALL add_new_booking(1, 2);     -- first booking, succeeds
CALL add_new_booking(1, 2);     -- same member/session again, should raise an error
UPDATE bookings SET rating = 5 WHERE booking_id = 1;  -- first-time rating, allowed
UPDATE bookings SET rating = 3 WHERE booking_id = 1;  -- second change, should raise an error
 

-- ---------------------------------------------------------------------
-- PHASE 10: AUDIT LOGGING
-- ---------------------------------------------------------------------
 
CREATE TABLE audit_log (
    log_id     INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    table_name VARCHAR(50) NOT NULL,
    operation  VARCHAR(10) NOT NULL,
    record_id  INT,
    changed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    old_data   JSONB,
    new_data   JSONB
);
 
CREATE OR REPLACE FUNCTION trg_audit_bookings()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO audit_log (table_name, operation, record_id, new_data)
        VALUES ('bookings', 'INSERT', NEW.booking_id, to_jsonb(NEW));
        RETURN NEW;
 
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO audit_log (table_name, operation, record_id, old_data, new_data)
        VALUES ('bookings', 'UPDATE', NEW.booking_id, to_jsonb(OLD), to_jsonb(NEW));
        RETURN NEW;
 
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO audit_log (table_name, operation, record_id, old_data)
        VALUES ('bookings', 'DELETE', OLD.booking_id, to_jsonb(OLD));
        RETURN OLD;
    END IF;
 
    RETURN NULL;
END;
$$;
 
CREATE TRIGGER trg_bookings_audit
AFTER INSERT OR UPDATE OR DELETE ON bookings
FOR EACH ROW
EXECUTE FUNCTION trg_audit_bookings();
 
-- Sample check 
INSERT INTO bookings (member_id, session_id, booking_date) VALUES (9, 3, CURRENT_DATE); 
UPDATE bookings SET session_id = 2 WHERE booking_id = 1;
DELETE FROM bookings WHERE booking_id = 1;

SELECT * FROM audit_log ORDER BY changed_at DESC;
 
 

-- ---------------------------------------------------------------------
-- PHASE 11: BUSINESS RULES IN THE DATABASE
-- ---------------------------------------------------------------------

CREATE OR REPLACE FUNCTION trg_award_loyalty_on_rating()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF OLD.rating IS NULL AND NEW.rating IS NOT NULL THEN
        UPDATE members SET loyalty_level = LEAST(loyalty_level + 1, 5) WHERE member_id = NEW.member_id;
    END IF;
 
    RETURN NEW;
END;
$$;
 
CREATE TRIGGER trg_loyalty_on_first_rating
AFTER UPDATE ON bookings
FOR EACH ROW
EXECUTE FUNCTION trg_award_loyalty_on_rating();
 
-- Sample check 
SELECT member_id, loyalty_level FROM members WHERE member_id = 1;
SELECT booking_id, rating FROM bookings WHERE rating IS NULL;
SELECT member_id, loyalty_level FROM members WHERE member_id = 1; 
 
