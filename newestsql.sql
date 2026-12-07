-- =====================================================
-- Campus Connect database (MySQL 8+ / MySQL Workbench)
-- Run: File > Open SQL Script > select this file > click the lightning bolt
-- =====================================================

DROP DATABASE IF EXISTS campus_connect;
CREATE DATABASE campus_connect CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE campus_connect;

-- ---------- Lookup tables ----------
CREATE TABLE categories (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(50) NOT NULL UNIQUE,
  icon VARCHAR(10),
  tagline VARCHAR(100)
);

CREATE TABLE clubs (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(80) NOT NULL UNIQUE,
  type VARCHAR(50),
  icon VARCHAR(10),
  description TEXT
);

-- ---------- Users ----------
CREATE TABLE admins (
  id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(50) NOT NULL UNIQUE,
  password_hash CHAR(64) NOT NULL          -- SHA-256 of 'cc:' + password (same as the web app)
);

CREATE TABLE students (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(120) NOT NULL UNIQUE,
  password_hash CHAR(64) NOT NULL,
  usn VARCHAR(20),
  dept VARCHAR(50),
  year TINYINT,
  phone VARCHAR(20),
  skills VARCHAR(255),
  bio TEXT,
  profile_pic MEDIUMBLOB,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ---------- Events ----------
CREATE TABLE events (
  id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(150) NOT NULL,
  category_id INT NOT NULL,
  club_id INT NOT NULL,
  event_date DATE NOT NULL,
  start_time TIME NOT NULL,
  end_time TIME NOT NULL,
  venue VARCHAR(150) NOT NULL,
  fee DECIMAL(8,2) NOT NULL DEFAULT 0,
  team_size TINYINT NOT NULL DEFAULT 1,
  capacity INT NOT NULL DEFAULT 100,
  icon VARCHAR(10) DEFAULT '🎉',
  description TEXT,
  created_by_admin INT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (category_id) REFERENCES categories(id),
  FOREIGN KEY (club_id) REFERENCES clubs(id),
  FOREIGN KEY (created_by_admin) REFERENCES admins(id) ON DELETE SET NULL,
  CHECK (team_size >= 1 AND capacity >= 1 AND fee >= 0)
);

-- ---------- Registrations ----------
CREATE TABLE registrations (
  id VARCHAR(20) PRIMARY KEY,               -- e.g. CC-2026-AB12CD34EF
  student_id INT NOT NULL,
  event_id INT NOT NULL,
  participant_name VARCHAR(100) NOT NULL,
  usn VARCHAR(20) NOT NULL,
  dept VARCHAR(50) NOT NULL,
  email VARCHAR(120) NOT NULL,
  team_name VARCHAR(100),
  transaction_id VARCHAR(50),
  payment_screenshot MEDIUMBLOB,
  payment_status ENUM('Not required','Pending','Verified') NOT NULL DEFAULT 'Not required',
  attended BOOLEAN NOT NULL DEFAULT FALSE,
  checked_in_at DATETIME NULL,
  terms_accepted BOOLEAN NOT NULL DEFAULT TRUE,
  registered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_student_event (student_id, event_id),
  FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
  FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE
);

CREATE TABLE registration_members (
  id INT AUTO_INCREMENT PRIMARY KEY,
  registration_id VARCHAR(20) NOT NULL,
  name VARCHAR(100) NOT NULL,
  usn VARCHAR(20) NOT NULL,
  email VARCHAR(120) NOT NULL,
  FOREIGN KEY (registration_id) REFERENCES registrations(id) ON DELETE CASCADE
);

-- ---------- Find My Team ----------
CREATE TABLE teams (
  id INT AUTO_INCREMENT PRIMARY KEY,
  event_id INT NOT NULL,
  name VARCHAR(100) NOT NULL,
  leader_id INT NOT NULL,
  skills_needed VARCHAR(255),
  FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE,
  FOREIGN KEY (leader_id) REFERENCES students(id) ON DELETE CASCADE
);

CREATE TABLE team_members (
  team_id INT NOT NULL,
  student_id INT NOT NULL,
  PRIMARY KEY (team_id, student_id),
  FOREIGN KEY (team_id) REFERENCES teams(id) ON DELETE CASCADE,
  FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE
);

CREATE TABLE team_requests (
  id INT AUTO_INCREMENT PRIMARY KEY,
  team_id INT NOT NULL,
  student_id INT NOT NULL,
  status ENUM('pending','accepted','rejected') NOT NULL DEFAULT 'pending',
  requested_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_team_student (team_id, student_id),
  FOREIGN KEY (team_id) REFERENCES teams(id) ON DELETE CASCADE,
  FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE
);

-- ---------- Certificates (uploaded by admin) ----------
CREATE TABLE certificates (
  id INT AUTO_INCREMENT PRIMARY KEY,
  registration_id VARCHAR(20) NOT NULL,
  file_name VARCHAR(255) NOT NULL,
  mime_type VARCHAR(100) NOT NULL,          -- image/png, image/jpeg, application/pdf
  file_data MEDIUMBLOB NOT NULL,            -- up to 16 MB
  uploaded_by INT NULL,
  uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (registration_id) REFERENCES registrations(id) ON DELETE CASCADE,
  FOREIGN KEY (uploaded_by) REFERENCES admins(id) ON DELETE SET NULL
);

-- ---------- Indexes ----------
CREATE INDEX idx_events_date ON events(event_date);
CREATE INDEX idx_reg_event ON registrations(event_id);

-- =====================================================
-- Seed data
-- =====================================================

-- Admin login: username 'admin', password 'bmsce'
INSERT INTO admins (username, password_hash)
VALUES ('admin', SHA2(CONCAT('cc:', 'bmsce'), 256));

INSERT INTO categories (name, icon, tagline) VALUES
('Hackathons','💻','Build something in a weekend'),
('Workshops','🛠️','Learn by doing'),
('Talks','🎤','Ideas worth hearing'),
('Seminars','📚','Go deep on a topic'),
('Debates','⚖️','Argue, persuade, win'),
('Volunteering','🤝','Serve your community'),
('Cultural','🎭','Music, dance and art'),
('Social','🎉','Meet people, make memories');

INSERT INTO clubs (name, type, icon, description) VALUES
('IEEE','Technology','📡','Technology and engineering community for technical events, workshops, hackathons and innovation.'),
('Rotaract','Service','🎗️','Student service organization for community service, leadership and social impact.'),
('NSS','Social Service','🌱','Social-service community for volunteering and community development.'),
('Ninaad','Music','🎶','Music community for Indian music, singing and performances.'),
('OS Code','Coding Club','🧑‍💻','Coding and open-source community for programming, development and contributions.'),
('Google Developers','Technology','🧩','Developer community for modern technologies, workshops and developer events.'),
('DanceAddix','Dance Club','💃','Dance community for choreography, performances, competitions and workshops.'),
('Rocketry','Aerospace','🚀','Student community for aerospace, rocketry and engineering projects.'),
('Upagraha','Astronomy','🔭','Astronomical society for astrophysics, space science and stargazing.'),
('Groove House','Western Music','🎸','Western music community for singers, musicians, bands and performers.');

INSERT INTO events (title, category_id, club_id, event_date, start_time, end_time, venue, fee, team_size, capacity, icon, description) VALUES
('CodeStorm Hackathon',1,5,DATE_ADD(CURDATE(), INTERVAL 6 DAY),'09:00','21:00','Innovation Lab, Block C',200,4,120,'💻','A 12-hour build sprint. Ship a working prototype and pitch it to industry judges.'),
('Web Development Workshop',2,6,DATE_ADD(CURDATE(), INTERVAL 3 DAY),'14:00','17:00','Seminar Hall 2',0,1,60,'🌐','Build and deploy a responsive site from scratch with modern HTML, CSS and JS.'),
('AI & Future Tech Talk',3,1,DATE_ADD(CURDATE(), INTERVAL 9 DAY),'11:00','12:30','Main Auditorium',0,1,200,'🤖','Researchers and founders discuss where AI is headed and what it means for careers.'),
('Entrepreneurship Seminar',4,2,DATE_ADD(CURDATE(), INTERVAL 12 DAY),'10:00','13:00','Conference Room A',100,1,80,'💡','Learn how to validate an idea, find co-founders and pitch to investors.'),
('Inter-College Debate',5,2,DATE_ADD(CURDATE(), INTERVAL 7 DAY),'10:00','16:00','Lecture Hall 5',150,2,40,'⚖️','Two-person teams argue motions on technology and society in knockout rounds.'),
('NSS Community Drive',6,3,DATE_ADD(CURDATE(), INTERVAL 4 DAY),'07:30','12:00','College Gate, Main Road',0,1,100,'🤝','Join us for a neighbourhood clean-up and a health awareness camp.'),
('Cultural Night',7,4,DATE_ADD(CURDATE(), INTERVAL 15 DAY),'18:00','22:00','Open Air Theatre',50,1,300,'🎭','An evening of music, dance and theatre by student performers.'),
('Social Awareness Campaign',8,3,DATE_ADD(CURDATE(), INTERVAL 8 DAY),'09:30','13:00','Central Plaza',0,3,50,'📣','Teams design and run street campaigns on mental health and road safety.'),
('Rocketry Basics Workshop',2,8,DATE_SUB(CURDATE(), INTERVAL 3 DAY),'10:00','15:00','Aero Lab',0,1,40,'🚀','Model rocket design, propulsion basics and a launch demo.');

-- =====================================================
-- Useful views
-- =====================================================

-- Seats left per event
CREATE VIEW v_event_seats AS
SELECT e.id, e.title, e.capacity,
       COUNT(r.id) AS registered,
       e.capacity - COUNT(r.id) AS seats_left
FROM events e
LEFT JOIN registrations r ON r.event_id = e.id
GROUP BY e.id, e.title, e.capacity;

-- Admin dashboard: registrations with student and event details
CREATE VIEW v_admin_registrations AS
SELECT r.id AS reg_id, r.participant_name, r.email, r.usn, e.title AS event,
       e.event_date, r.payment_status, r.attended, r.checked_in_at,
       (SELECT COUNT(*) FROM certificates c WHERE c.registration_id = r.id) AS certificates_issued
FROM registrations r
JOIN events e ON e.id = r.event_id;

-- =====================================================
-- Example queries your backend will use
-- =====================================================
-- Admin login check:
--   SELECT id FROM admins WHERE username='admin' AND password_hash = SHA2(CONCAT('cc:', ?), 256);
-- Student login check:
--   SELECT * FROM students WHERE email = ? AND password_hash = ?;
-- Upcoming events:
--   SELECT * FROM events WHERE event_date >= CURDATE() ORDER BY event_date;
-- Certificates for a student:
--   SELECT c.id, c.file_name, c.mime_type, e.title
--   FROM certificates c
--   JOIN registrations r ON r.id = c.registration_id
--   JOIN events e ON e.id = r.event_id
--   WHERE r.student_id = ?;

-- Quick check after running
SELECT * FROM v_event_seats;

SELECT @@port, @@hostname;
SHOW DATABASES;
USE campus_connect;

CREATE TABLE IF NOT EXISTS feedback (
  id INT AUTO_INCREMENT PRIMARY KEY,
  registration_id VARCHAR(20) NOT NULL UNIQUE,
  rating TINYINT NOT NULL,
  comments TEXT NOT NULL,
  submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (registration_id) REFERENCES registrations(id) ON DELETE CASCADE
);

ALTER TABLE events ADD COLUMN payment_qr MEDIUMTEXT NULL;

ALTER TABLE registrations ADD COLUMN reminder_sent BOOLEAN NOT NULL DEFAULT FALSE;

USE campus_connect;

ALTER TABLE events ADD COLUMN is_utsav BOOLEAN NOT NULL DEFAULT FALSE;

CREATE TABLE IF NOT EXISTS utsav_announcements (
  id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(150) NOT NULL,
  body TEXT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

USE campus_connect;
ALTER TABLE events ADD COLUMN is_utsav BOOLEAN NOT NULL DEFAULT FALSE;
CREATE TABLE IF NOT EXISTS utsav_announcements (
  id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(150) NOT NULL,
  body TEXT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


USE campus_connect;

CREATE TABLE IF NOT EXISTS certificate_templates (
  event_id INT PRIMARY KEY,
  image MEDIUMBLOB NOT NULL,
  name_x DECIMAL(5,2) NOT NULL DEFAULT 50,
  name_y DECIMAL(5,2) NOT NULL DEFAULT 50,
  font_size DECIMAL(4,1) NOT NULL DEFAULT 6,
  color CHAR(7) NOT NULL DEFAULT '#111111',
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE
);

ALTER TABLE certificates ADD COLUMN emailed_at TIMESTAMP NULL;
