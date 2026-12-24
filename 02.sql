-- №2. Выполнять по порядку. Повторный запуск пересоздаёт только отчёт lab2_report.
-- 1. Неоплаченные отправления с положительной объявленной ценностью.
SELECT o.* FROM offices o
WHERE EXISTS (SELECT 1 FROM mail m WHERE m.office_id=o.office_id
              AND NOT m.paid AND m.declared_value > 0)
ORDER BY office_id;

-- 2. Строго больше удвоенной ценности. NULL не участвует, 0 участвует.
SELECT track FROM mail WHERE cost > 2 * declared_value ORDER BY track;

-- 3. Одна строка на отправление.
DROP TABLE IF EXISTS lab2_report;
CREATE TABLE lab2_report AS
SELECT o.*, m.track, m.sent_at::date AS sent_date
FROM offices o JOIN mail m USING (office_id)
WHERE NOT m.paid AND m.declared_value > 0;
ALTER TABLE lab2_report ADD PRIMARY KEY (track);
SELECT * FROM lab2_report ORDER BY track;

-- 4. Осень любого года, без повторного добавления того же трека.
INSERT INTO lab2_report
SELECT o.*, m.track, m.sent_at::date
FROM offices o JOIN mail m USING (office_id)
WHERE EXTRACT(MONTH FROM m.received_at) BETWEEN 9 AND 11
ON CONFLICT (track) DO NOTHING
RETURNING *;

-- 5. Добавляем город только один раз.
UPDATE lab2_report SET address = 'г. Москва, ' || address
WHERE postal_code LIKE '115%' AND address NOT LIKE 'г. Москва,%'
RETURNING *;

-- 6. Удаляем все строки таких отделений, включая их цифровые треки.
DELETE FROM lab2_report WHERE office_id IN
 (SELECT office_id FROM lab2_report WHERE track ~ '[^0-9]')
RETURNING *;
SELECT * FROM lab2_report ORDER BY track;

-- 7. Пн–Пт после 18:00. Показываем также нулевые результаты.
SELECT o.city, o.office_id, o.address, count(m.track) AS parcel_count
FROM offices o LEFT JOIN mail m ON o.office_id=m.office_id
 AND EXTRACT(ISODOW FROM m.received_at) BETWEEN 1 AND 5
 AND m.received_at::time > TIME '18:00'
GROUP BY o.city, o.office_id, o.address ORDER BY o.city,o.office_id;
