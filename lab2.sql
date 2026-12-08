-- 1. Выбрать почтовые отделения, в которых присутствуют факты неоплаты 
-- корреспонденции с объявленной ценностью.
SELECT DISTINCT po.*
FROM post_offices po
JOIN mail_acceptance ma ON po.office_id = ma.office_id
WHERE ma.is_paid = FALSE 
  AND ma.declared_value IS NOT NULL 
  AND ma.declared_value > 0;
-- 2. Выбрать трек-номера отправлений, итоговая стоимость которых более чем 
-- в два раза превышает объявленную ценность.
SELECT track_number
FROM mail_acceptance
WHERE declared_value IS NOT NULL 
  AND total_cost > (declared_value * 2);
-- 3. Создать таблицу, содержащую данные 1 запроса с указанием трек-номеров 
-- и даты отправки корреспонденции.
CREATE TABLE unpaid_valuable_mail AS
SELECT DISTINCT 
    po.*, 
    ma.track_number, 
    ma.dispatch_datetime
FROM post_offices po
JOIN mail_acceptance ma ON po.office_id = ma.office_id
WHERE ma.is_paid = FALSE 
  AND ma.declared_value IS NOT NULL 
  AND ma.declared_value > 0;
-- 4. Добавить в таблицу отделения, осуществлявшие прием корреспонденции 
-- в осенний период.
INSERT INTO unpaid_valuable_mail
SELECT DISTINCT 
    po.*, 
    ma.track_number, 
    ma.dispatch_datetime
FROM post_offices po
JOIN mail_acceptance ma ON po.office_id = ma.office_id
WHERE EXTRACT(MONTH FROM ma.acceptance_datetime) IN (9, 10, 11);
-- 5. В созданной таблице всем почтовым отделениям с индексом, начинающимся на 115, 
-- добавить в адрес «г. Москва».
UPDATE unpaid_valuable_mail
SET address = CONCAT('г. Москва, ', address)
WHERE postal_code LIKE '115%';
-- 6. Удалить из созданной таблицы все отделения, в которых трек-номера сообщений 
-- содержат какие-либо символы, кроме цифр.
DELETE FROM unpaid_valuable_mail
WHERE track_number !~ '^[0-9]+$';
-- 7. Посчитать количество принятых посылок в будни после 18:00 в каждом городе 
-- для каждого отделения.
SELECT 
    po.city, 
    po.office_id, 
    po.address, 
    COUNT(ma.track_number) AS parcels_count
FROM post_offices po
JOIN mail_acceptance ma ON po.office_id = ma.office_id
WHERE EXTRACT(ISODOW FROM ma.acceptance_datetime) <= 5
  AND EXTRACT(HOUR FROM ma.acceptance_datetime) >= 18
GROUP BY po.city, po.office_id, po.address;