-- Run once in MySQL Workbench
USE campus_connect;

ALTER TABLE events ADD COLUMN is_utsav BOOLEAN NOT NULL DEFAULT FALSE;

CREATE TABLE IF NOT EXISTS utsav_announcements (
  id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(150) NOT NULL,
  body TEXT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Optional: show the existing Cultural events in the Utsav section
-- UPDATE events SET is_utsav = TRUE WHERE category_id = (SELECT id FROM categories WHERE name = 'Cultural');
