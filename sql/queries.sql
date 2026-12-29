-- SQL-запросы для проверки данных интернет-магазина (диалект SQLite)
-- Схема и тестовые данные: schema_and_data.sql · результаты прогона: results.md
-- Схема: users(id, name, phone, created_at)
--        orders(id, user_id, status, total, created_at)
--        order_items(id, order_id, product_id, qty, price)
--        products(id, name, price, is_active)
--        payments(id, order_id, amount, status, paid_at)

-- 1. Заказы конкретного пользователя, новые сверху
SELECT id, status, total, created_at
FROM orders
WHERE user_id = 1
ORDER BY created_at DESC;

-- 2. Найти пользователя по номеру телефона (проверка после регистрации)
SELECT id, name, phone FROM users WHERE phone = '+77010000005';

-- 3. Дубли телефонов (регистрация не должна их допускать)
SELECT phone, COUNT(*) AS cnt
FROM users
GROUP BY phone
HAVING COUNT(*) > 1;

-- 4. Оплаченные заказы без успешного платежа
SELECT o.id, o.status
FROM orders o
LEFT JOIN payments p ON p.order_id = o.id AND p.status = 'success'
WHERE o.status = 'paid' AND p.id IS NULL;

-- 5. Сумма заказа не совпадает с суммой позиций
SELECT o.id, o.total, SUM(oi.qty * oi.price) AS items_sum
FROM orders o
JOIN order_items oi ON oi.order_id = o.id
GROUP BY o.id, o.total
HAVING o.total <> SUM(oi.qty * oi.price);

-- 6. Сумма платежа не совпадает с суммой заказа
SELECT o.id, o.total, p.amount
FROM orders o
JOIN payments p ON p.order_id = o.id
WHERE p.status = 'success' AND p.amount <> o.total;

-- 7. Заказы с неактивными (снятыми с продажи) товарами
SELECT DISTINCT oi.order_id, pr.name
FROM order_items oi
JOIN products pr ON pr.id = oi.product_id
WHERE pr.is_active = 0;

-- 8. Позиции с некорректным количеством или ценой
SELECT * FROM order_items WHERE qty <= 0 OR price < 0;

-- 9. Заказы без позиций
SELECT o.id
FROM orders o
LEFT JOIN order_items oi ON oi.order_id = o.id
WHERE oi.id IS NULL;

-- 10. Количество заказов по статусам за последние 7 дней
SELECT status, COUNT(*) AS cnt
FROM orders
WHERE created_at >= datetime('now', '-7 days')
GROUP BY status
ORDER BY cnt DESC;

-- 11. Топ-5 товаров по количеству продаж
SELECT pr.name, SUM(oi.qty) AS sold
FROM order_items oi
JOIN products pr ON pr.id = oi.product_id
GROUP BY pr.name
ORDER BY sold DESC
LIMIT 5;

-- 12. Пользователи без единого заказа
SELECT u.id, u.name
FROM users u
LEFT JOIN orders o ON o.user_id = u.id
WHERE o.id IS NULL;

-- 13. Заказ «завис» в статусе new дольше суток
SELECT id, created_at
FROM orders
WHERE status = 'new' AND created_at < datetime('now', '-1 day');

-- 14. Цена в позиции отличается от текущей цены товара (проверка, что цена фиксируется на момент заказа)
SELECT oi.order_id, pr.name, oi.price AS price_in_order, pr.price AS current_price
FROM order_items oi
JOIN products pr ON pr.id = oi.product_id
WHERE oi.price <> pr.price;

-- 15. Средний чек по пользователям с 3+ заказами
SELECT user_id, COUNT(*) AS orders_cnt, ROUND(AVG(total), 2) AS avg_total
FROM orders
GROUP BY user_id
HAVING COUNT(*) >= 3;

-- 16. Количество заказов у каждого пользователя, включая тех, у кого заказов нет
SELECT u.name, COUNT(o.id) AS orders_count
FROM users u
LEFT JOIN orders o ON u.id = o.user_id
GROUP BY u.id, u.name;

-- 17. Пользователи с суммой оплаченных и доставленных заказов больше 50
SELECT u.name, ROUND(SUM(o.total), 2) AS total_amount
FROM users u
JOIN orders o ON u.id = o.user_id
WHERE o.status IN ('paid', 'delivered')
GROUP BY u.id, u.name
HAVING SUM(o.total) > 50;

-- 18. Заказы дороже среднего чека
SELECT id, total
FROM orders
WHERE total > (SELECT AVG(total) FROM orders);

-- 19. Дата последнего заказа каждого пользователя, новые сверху
SELECT u.name, MAX(o.created_at) AS last_order_date
FROM users u
INNER JOIN orders o ON u.id = o.user_id
GROUP BY u.id, u.name
ORDER BY last_order_date DESC;

-- 20. Вторая по величине цена товара
SELECT MAX(price) AS second_highest_price
FROM products
WHERE price < (SELECT MAX(price) FROM products);
