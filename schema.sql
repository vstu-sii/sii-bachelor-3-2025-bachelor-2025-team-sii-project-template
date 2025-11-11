DROP TABLE IF EXISTS inventory_records;
DROP TABLE IF EXISTS detected_items;
DROP TABLE IF EXISTS ai_results;
DROP TABLE IF EXISTS photos;
DROP TABLE IF EXISTS items;
DROP TABLE IF EXISTS shelves;
DROP TABLE IF EXISTS users;

DROP DATABASE IF EXISTS mydb;
CREATE DATABASE IF NOT EXISTS mydb;
USE mydb;

-- ===========================
-- Пользователи
-- ===========================
CREATE TABLE users (
    user_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    role VARCHAR(50) DEFAULT 'staff',
    email VARCHAR(150) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ===========================
-- Полки
-- ===========================
CREATE TABLE shelves (
    shelf_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    location VARCHAR(200) NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ===========================
-- Фото
-- ===========================
CREATE TABLE photos (
    photo_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    shelf_id BIGINT UNSIGNED NOT NULL,
    user_id BIGINT UNSIGNED,
    path TEXT NOT NULL,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ai_result_id BIGINT UNSIGNED,
    FOREIGN KEY (shelf_id) REFERENCES shelves(shelf_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL
);

-- ===========================
-- Результаты AI
-- ===========================
CREATE TABLE ai_results (
    ai_result_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    photo_id BIGINT UNSIGNED UNIQUE NOT NULL,
    confidence FLOAT,
    processing_time INT,
    FOREIGN KEY (photo_id) REFERENCES photos(photo_id) ON DELETE CASCADE
);

-- ===========================
-- Предметы
-- ===========================
CREATE TABLE items (
    item_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    category VARCHAR(100),
    barcode VARCHAR(100) UNIQUE,
    weight FLOAT,
    volume FLOAT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ===========================
-- Обнаруженные предметы
-- ===========================
CREATE TABLE detected_items (
    detected_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    ai_result_id BIGINT UNSIGNED NOT NULL,
    item_id BIGINT UNSIGNED NOT NULL,
    confidence FLOAT,
    bbox_coordinates TEXT,
    FOREIGN KEY (ai_result_id) REFERENCES ai_results(ai_result_id) ON DELETE CASCADE,
    FOREIGN KEY (item_id) REFERENCES items(item_id) ON DELETE CASCADE
);

-- ===========================
-- Инвентаризация
-- ===========================
CREATE TABLE inventory_records (
    record_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    shelf_id BIGINT UNSIGNED NOT NULL,
    item_id BIGINT UNSIGNED NOT NULL,
    quantity INT DEFAULT 0,
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (shelf_id) REFERENCES shelves(shelf_id) ON DELETE CASCADE,
    FOREIGN KEY (item_id) REFERENCES items(item_id) ON DELETE CASCADE
);

-- ===========================
-- Индексы
-- ===========================
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_photos_shelf ON photos(shelf_id);
CREATE INDEX idx_detected_items_ai ON detected_items(ai_result_id);
CREATE INDEX idx_detected_items_item ON detected_items(item_id);
CREATE INDEX idx_inventory_shelf ON inventory_records(shelf_id);
CREATE INDEX idx_inventory_item ON inventory_records(item_id);

