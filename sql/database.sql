-- Run this in MySQL Workbench (or command line) BEFORE running the project.

CREATE DATABASE IF NOT EXISTS routefinder;
USE routefinder;

-- One row per registered user. Passwords are stored as a SHA-256 hash,
-- never as plain text (see util/PasswordUtil.java).
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- One row per route search. user_id links each search back to the user
-- who made it, so "Recent Searches" can show only that user's history.
CREATE TABLE IF NOT EXISTS location_search (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    source_address VARCHAR(255) NOT NULL,
    dest_address VARCHAR(255) NOT NULL,
    source_lat DOUBLE,
    source_lng DOUBLE,
    avg_speed DOUBLE,
    search_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id)
);
