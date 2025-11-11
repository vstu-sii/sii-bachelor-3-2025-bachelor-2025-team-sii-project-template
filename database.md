База данных (описание) — Автоматическая инвентаризация вещей по фото полок

> ER-диаграмма:


---

## 1. Таблица `users` — Пользователи
**Назначение:** хранение данных о пользователях системы.

**Поля:**
- `user_id` — BIGINT UNSIGNED, PK, автоинкремент  
- `name` — VARCHAR(150), имя пользователя  
- `role` — VARCHAR(50), роль (по умолчанию 'staff')  
- `email` — VARCHAR(150), уникальный email  
- `password_hash` — TEXT, хэш пароля  
- `created_at` — TIMESTAMP, дата создания записи  

**Индексы:** `idx_users_email` — ускоряет поиск по email  

---

## 2. Таблица `shelves` — Полки
**Назначение:** хранение информации о полках.

**Поля:**
- `shelf_id` — BIGINT UNSIGNED, PK, автоинкремент  
- `location` — VARCHAR(200), расположение полки  
- `description` — TEXT, описание  
- `created_at` — TIMESTAMP  

**Связи:**  
- `photos.shelf_id` → `shelves.shelf_id`  
- `inventory_records.shelf_id` → `shelves.shelf_id`  

---

## 3. Таблица `photos` — Фото полок
**Назначение:** хранение загруженных фото.

**Поля:**
- `photo_id` — BIGINT UNSIGNED, PK  
- `shelf_id` — BIGINT UNSIGNED, FK на `shelves.shelf_id`  
- `user_id` — BIGINT UNSIGNED, FK на `users.user_id`  
- `path` — TEXT, путь к файлу  
- `timestamp` — TIMESTAMP  
- `ai_result_id` — BIGINT UNSIGNED, FK на `ai_results.ai_result_id`  

**Индексы:** `idx_photos_shelf`  

---

## 4. Таблица `ai_results` — Результаты AI
**Назначение:** хранение результатов обработки фото AI.

**Поля:**
- `ai_result_id` — BIGINT UNSIGNED, PK  
- `photo_id` — BIGINT UNSIGNED, FK на `photos.photo_id`, уникальное  
- `confidence` — FLOAT, уверенность модели  
- `processing_time` — INT, время обработки в мс  

**Связи:**  
- `detected_items.ai_result_id` → `ai_results.ai_result_id`  

**Индексы:** `idx_detected_items_ai`  

---

## 5. Таблица `items` — Каталог предметов
**Назначение:** информация обо всех предметах.

**Поля:**
- `item_id` — BIGINT UNSIGNED, PK  
- `name` — VARCHAR(200)  
- `category` — VARCHAR(100)  
- `barcode` — VARCHAR(100), уникальный  
- `weight` — FLOAT  
- `volume` — FLOAT  
- `created_at` — TIMESTAMP  

**Индексы:** `idx_detected_items_item`  

---

## 6. Таблица `detected_items` — Обнаруженные предметы
**Назначение:** хранение данных о предметах, найденных AI.

**Поля:**
- `detected_id` — BIGINT UNSIGNED, PK  
- `ai_result_id` — BIGINT UNSIGNED, FK на `ai_results.ai_result_id`  
- `item_id` — BIGINT UNSIGNED, FK на `items.item_id`  
- `confidence` — FLOAT  
- `bbox_coordinates` — TEXT (JSON с координатами)  

---

## 7. Таблица `inventory_records` — Текущая инвентаризация
**Назначение:** хранение текущего количества предметов на полках.

**Поля:**
- `record_id` — BIGINT UNSIGNED, PK  
- `shelf_id` — BIGINT UNSIGNED, FK на `shelves.shelf_id`  
- `item_id` — BIGINT UNSIGNED, FK на `items.item_id`  
- `quantity` — INT, по умолчанию 0  
- `last_updated` — TIMESTAMP  

**Индексы:**  
- `idx_inventory_shelf`  
- `idx_inventory_item`  

---

## 📌 Примечания
- Все связи через FOREIGN KEY с каскадными правилами (CASCADE / SET NULL).  
- Для наглядности вставьте скриншот ER-диаграммы сверху документа.  
- Индексы ускоряют поиск по часто используемым полям.

