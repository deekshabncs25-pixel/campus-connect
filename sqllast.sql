-- Run once in MySQL Workbench
USE campus_connect;

ALTER TABLE events ADD COLUMN points_by_proctor BOOLEAN NOT NULL DEFAULT FALSE;