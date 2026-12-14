--2.3 Проверка ограничений
SELECT * FROM bookings;

--INSERT INTO guests VALUES 
--(22, NULL, '+7284427', NULL);
--**Ошибка:** \[ERROR:  null value in column "surname" of relation "guests" violates not-null constraint Failing row contains (22, null, +7284427, null). 

--INSERT INTO cafe_tables VALUES
--(111, 1, false, 'зал');
--**Ошибка:** \[ERROR:  duplicate key value violates unique constraint "cafe_tables_table_number_key" Key (table_number)=(1) already exists. 

--INSERT INTO cafe_tables VALUES
--(112, 12, false, 'бассейн');
--**Ошибка:** \[ERROR:  new row for relation "cafe_tables" violates check constraint "cafe_tables_zone_check" Failing row contains (112, 12, f, бассейн). 

--INSERT INTO bookings VALUES
--(1000, 108, '11:00', '2026-12-12', NULL);
--**Ошибка:** \[ERROR:  insert or update on table "bookings" violates foreign key constraint "bookings_guest_id_fkey" Key (guest_id)=(1000) is not present in table "guests". 

--INSERT INTO guests VALUES 
--(1, 'Конов', '+743523', NULL);
--**Ошибка:** \[ERROR:  duplicate key value violates unique constraint "guests_pkey" Key (guest_id)=(1) already exists. 

--2.4.1 поменять время у столика, который был забронирован на 1 декабря 2026 года, на 7 утра
SELECT booking_time 
FROM bookings 
WHERE booking_time = '10:00' AND booking_data = '2026-12-01';

UPDATE bookings
SET booking_time = '7:00'
WHERE booking_time = '10:00' AND booking_data = '2026-12-01';

SELECT booking_time, booking_data FROM bookings;

--2.4.2 поменять тип зоны у столов между id 102 и 104 на веранду
SELECT table_id, zone FROM cafe_tables;

SELECT table_id, zone
FROM cafe_tables 
WHERE table_id BETWEEN 102 AND 104 AND zone IN ('веранда', 'VIP');

UPDATE cafe_tables
SET zone = 'зал'
WHERE table_id BETWEEN 102 AND 104 AND zone IN ('веранда', 'VIP');

SELECT table_id, zone FROM cafe_tables;

 
--2.5 удалить строки, где нет комментария и id стола больше 103
SELECT guest_id, table_id, comment 
FROM bookings
WHERE comment IS NULL AND table_id > 103;

DELETE FROM bookings 
WHERE comment IS NULL AND table_id > 103;

SELECT guest_id, table_id, comment 
FROM bookings;

--2.6 Удаление строки, на которую есть ссылка
--DELETE FROM guests 
--WHERE guest_id = 1;
--**Ошибка:** \[ERROR:  update or delete on table "guests" violates foreign key constraint "bookings_guest_id_fkey" on table "bookings" Key (guest_id)=(1) is still referenced from table "bookings". 

--3.1 выбрать те строки таблице, где 12 декабря 26 года было меньше 4 гостей или время брони было позднее 19:00.
SELECT guest_count, booking_data, booking_time FROM bookings
WHERE booking_data = '2026-12-03' AND (guest_count <= 3  OR booking_time > '19:00');

SELECT guest_count, booking_data, booking_time FROM bookings
WHERE booking_data = '2026-12-03' AND guest_count <= 3  OR booking_time > '19:00';

--3.2 (3.2)Какие брони сделаны на период с 1 по 14 декабря 2026 года?
SELECT table_id, guest_id, booking_data FROM bookings
WHERE booking_data BETWEEN '2026-12-01' AND '2026-12-14';

--3.3 (3.3)Какие столики находятся в зонах «веранда», «VIP» или «бар»?
SELECT table_number, zone FROM cafe_tables
WHERE zone IN ('веранда', 'бар', 'VIP');

--3.4 (3.4)У каких гостей номер телефона начинается на «+7999»?
SELECT guest_id, surname, phone FROM guests
WHERE phone LIKE '+7999%';

--3.5 (3.5)К каким броням не назначен официант?
SELECT table_id, waiter_id FROM bookings
WHERE waiter_id IS NULL;

SELECT table_id, waiter_id FROM bookings
WHERE waiter_id = NULL;

--3.6 найти сколько разных людей бронировали столики после 17:00
SELECT DISTINCT(guest_id)
FROM bookings
WHERE booking_time > '13:00';

SELECT guest_id
FROM bookings
WHERE booking_time > '13:00';

--3.7 отсортировать людей по забронированному времени
SELECT guest_id, booking_time
FROM bookings
ORDER BY guest_id NULLS LAST, booking_time;

--3.8 вывести гостей у которых статус подтвержден или пришел, отсортировать по статусу и дате, вевести два гостя через 3
SELECT guest_id, booking_data, status
FROM bookings
WHERE status in ('подтверждена', 'пришли')
ORDER BY status DESC NULLS LAST, booking_data
LIMIT 2 OFFSET 3;

--4.1 выбрать самое ранне, популярное и позднее время бронирования. количество строк
SELECT min(booking_time) AS min_time,
	   max(booking_time) AS max_time,
	   avg(booking_time) AS popular_time,
	   count(*) AS rows
FROM bookings;

--4.2 (4.2)Сколько разных гостей бронировали столики в ноябре?
SELECT count(DISTINCT guest_id) AS guests,
	   count(*) AS rows
FROM bookings
WHERE booking_data BETWEEN '2026-11-01' AND '2026-11-30';

--4.3 guest.email и bookings.waiter_id
SELECT count(*) AS rows,
	   count(email) AS email_count
FROM guests;


SELECT avg(waiter_id) AS average
FROM bookings;

--4.4 cafe_tables.table_number
SELECT sum(guest_count) / count(guest_count) AS simple_,
	   avg(guest_count) AS average,
	   sum(guest_count)::numeric / count(guest_count)::numeric AS numer
FROM bookings;

--4.5 (4.5)Сколько раз бронировали каждый столик?
SELECT table_id, count(*) AS booking_count
FROM bookings
GROUP BY table_id
ORDER BY table_id;

--4.6 сколько раз бронировали каждый столик в какой-либо день
SELECT table_id, booking_data, count(*) AS n
FROM bookings
GROUP BY table_id, booking_data;

--4.7 Какие гости в 2026 году больше одного раза пришли по брони (статус «пришли»)?
SELECT guest_id, count(*) AS how_many_times
FROM bookings
WHERE status = 'пришли' AND booking_data BETWEEN '2026-01-01' AND '2026-12-31'
GROUP BY guest_id
HAVING count(*) > 1;

--4.8 Какие гости в 2026 году больше одного раза пришли по брони (статус «пришли»)? (error)
--SELECT guest_id, count(*) AS how_many_times
--FROM bookings
--WHERE status = 'пришли' AND booking_data BETWEEN '2026-01-01' AND '2026-12-31' AND count(*) > 1
--GROUP BY guest_id;

--5.1 CROSS JOIN guests и cafe_tables
SELECT g.surname, t.table_number
FROM guests g
CROSS JOIN cafe_tables t;

--5.2 (5.2)Список «гость — номер столика — зона — дата брони»
SELECT g.guest_id, g.surname, c.table_number, b.booking_data, c.zone 
FROM bookings b
JOIN guests g ON g.guest_id = b.guest_id
JOIN cafe_tables c ON c.table_id = b.table_id;

-- тот же запрос без псевдонима у общего столбца 
--SELECT guest_id, g.surname, c.table_number, b.booking_data, c.zone 
--FROM bookings b
--JOIN guests g ON g.guest_id = b.guest_id
--JOIN cafe_tables c ON c.table_id = b.table_id;

--5.3 Соединить таблицу саму с собой и найдите «тёзок»: пары строк с одинаковым названием и разными ключами. Каждая пара должна выводиться один раз.\]
SELECT g.surname AS surname1, a.surname AS surname2, g.guest_id 
FROM guests g
JOIN guests a ON a.surname = g.surname
WHERE g.guest_id < a.guest_id;

--5.4 найти гостей и статус их брони
SELECT g.guest_id, g.surname, b.booking_data, b.status
FROM guests g
LEFT JOIN bookings b ON b.guest_id = g.guest_id
ORDER BY g.guest_id, b.booking_data;

--5.5 (5.5)Какие столики ни разу не бронировались?
SELECT t.table_id, t.table_number, t.zone
FROM bookings b
RIGHT JOIN cafe_tables t ON b.table_id = t.table_id
WHERE b.table_id IS NULL;

SELECT t.table_id, t.table_number, t.zone
FROM cafe_tables t
LEFT JOIN bookings b ON b.table_id = t.table_id
WHERE b.table_id IS NULL;

SELECT c.table_id, b.table_id, b.guest_id
FROM cafe_tables c
FULL JOIN bookings b ON c.table_id = b.table_id
WHERE c.table_id IS NULL OR b.table_id IS NULL;

--5.6 посчитать сколько штук email есть у каждого человека
SELECT g.email, g.surname,
	count(*) AS email1,
	count(g.email) AS email2
FROM guests g
LEFT JOIN bookings b ON b.guest_id = g.guest_id
GROUP BY g.guest_id, g.surname
ORDER BY g.guest_id;


--5.7 выводит гостей, чьи фамилии заканчиваются на 'а'

-- вариант 1: условие в ON
SELECT g.email, g.surname, b.table_id
FROM guests g
LEFT JOIN bookings b ON b.guest_id = g.guest_id AND g.surname LIKE '%а'
GROUP BY g.guest_id, g.surname, b.table_id
ORDER BY g.guest_id;

-- вариант 2: условие в WHERE
SELECT g.email, g.surname, b.table_id
FROM guests g
LEFT JOIN bookings b ON b.guest_id = g.guest_id
WHERE g.surname LIKE '%а'
GROUP BY g.guest_id, g.surname, b.table_id
ORDER BY g.guest_id;

--5.8 Сколько гостей всего обслужил каждый официант? Только официанты с 2 и более бронями
SELECT w.waiter_surname, sum(b.guest_count) AS guests
FROM waiters w
JOIN bookings b ON b.waiter_id = w.waiter_id
GROUP BY w.waiter_surname
HAVING count(b.guest_count) >= 2;

SELECT w.waiter_id, w.waiter_surname, sum(b.guest_count) AS guests
FROM waiters w
JOIN bookings b ON b.waiter_id = w.waiter_id
GROUP BY w.waiter_id, w.waiter_surname
HAVING count(b.guest_count) >= 2
ORDER BY w.waiter_id;

--5.9
--guests: ключи guest_id IN (2,3,7,8); bookings: ключи guest_id IN (2, 3, 4)

SELECT g.surname, g.guest_id AS g_guest, b.guest_id AS b_guest, booking_data
FROM (SELECT * FROM guests WHERE guest_id IN (2, 3, 7, 8)) g
INNER JOIN (SELECT * FROM bookings WHERE guest_id IN (2, 3, 4)) b ON g.guest_id = b.guest_id
ORDER BY g.guest_id, b.booking_data;

SELECT g.surname, g.guest_id AS g_guest, b.guest_id AS b_guest, booking_data
FROM (SELECT * FROM guests WHERE guest_id IN (2, 3, 7, 8)) g
LEFT JOIN (SELECT * FROM bookings WHERE guest_id IN (2, 3, 4)) b ON g.guest_id = b.guest_id
ORDER BY g.guest_id, b.booking_data; 

SELECT g.surname, g.guest_id AS g_guest, b.guest_id AS b_guest, booking_data
FROM (SELECT * FROM guests WHERE guest_id IN (2, 3, 7, 8)) g
RIGHT JOIN (SELECT * FROM bookings WHERE guest_id IN (2, 3, 4)) b ON g.guest_id = b.guest_id
ORDER BY g.guest_id, b.booking_data; 

SELECT g.surname, g.guest_id AS g_guest, b.guest_id AS b_guest, booking_data
FROM (SELECT * FROM guests WHERE guest_id IN (2, 3, 7, 8)) g
FULL JOIN (SELECT * FROM bookings WHERE guest_id IN (2, 3, 4)) b ON g.guest_id = b.guest_id
ORDER BY g.guest_id, b.booking_data; 







	













