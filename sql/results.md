# Результаты прогона SQL-запросов

База: SQLite, схема и данные — [schema_and_data.sql](schema_and_data.sql). Запросы — [queries.sql](queries.sql).
В данные специально заложены дефекты; ниже видно, какой запрос какой дефект нашёл.

### 1. Заказы конкретного пользователя, новые сверху
```sql
SELECT id, status, total, created_at
FROM orders
WHERE user_id = 1
ORDER BY created_at DESC;
```
| id | status | total | created_at |
|---|---|---|---|
| 103 | paid | 29.99 | … |
| 102 | paid | 15.99 | … |
| 101 | delivered | 39.98 | … |

### 2. Найти пользователя по номеру телефона (проверка после регистрации)
```sql
SELECT id, name, phone FROM users WHERE phone = '+77010000005';
```
| id | name | phone |
|---|---|---|
| 5 | Мария | +77010000005 |

### 3. Дубли телефонов (регистрация не должна их допускать)
```sql
SELECT phone, COUNT(*) AS cnt
FROM users
GROUP BY phone
HAVING COUNT(*) > 1;
```
| phone | cnt |
|---|---|
| +77010000002 | 2 |

### 4. Оплаченные заказы без успешного платежа
```sql
SELECT o.id, o.status
FROM orders o
LEFT JOIN payments p ON p.order_id = o.id AND p.status = 'success'
WHERE o.status = 'paid' AND p.id IS NULL;
```
| id | status |
|---|---|
| 104 | paid |

### 5. Сумма заказа не совпадает с суммой позиций
```sql
SELECT o.id, o.total, SUM(oi.qty * oi.price) AS items_sum
FROM orders o
JOIN order_items oi ON oi.order_id = o.id
GROUP BY o.id, o.total
HAVING o.total <> SUM(oi.qty * oi.price);
```
| id | total | items_sum |
|---|---|---|
| 105 | 30 | 31.98 |
| 108 | 15.99 | 12.99 |

### 6. Сумма платежа не совпадает с суммой заказа
```sql
SELECT o.id, o.total, p.amount
FROM orders o
JOIN payments p ON p.order_id = o.id
WHERE p.status = 'success' AND p.amount <> o.total;
```
| id | total | amount |
|---|---|---|
| 103 | 29.99 | 25 |

### 7. Заказы с неактивными (снятыми с продажи) товарами
```sql
SELECT DISTINCT oi.order_id, pr.name
FROM order_items oi
JOIN products pr ON pr.id = oi.product_id
WHERE pr.is_active = 0;
```
| order_id | name |
|---|---|
| 104 | Куртка |

### 8. Позиции с некорректным количеством или ценой
```sql
SELECT * FROM order_items WHERE qty <= 0 OR price < 0;
```
| id | order_id | product_id | qty | price |
|---|---|---|---|---|
| 9 | 108 | 5 | 0 | 7.99 |

### 9. Заказы без позиций
```sql
SELECT o.id
FROM orders o
LEFT JOIN order_items oi ON oi.order_id = o.id
WHERE oi.id IS NULL;
```
| id |
|---|
| 107 |

### 10. Количество заказов по статусам за последние 7 дней
```sql
SELECT status, COUNT(*) AS cnt
FROM orders
WHERE created_at >= datetime('now', '-7 days')
GROUP BY status
ORDER BY cnt DESC;
```
| status | cnt |
|---|---|
| paid | 4 |
| new | 2 |

### 11. Топ-5 товаров по количеству продаж
```sql
SELECT pr.name, SUM(oi.qty) AS sold
FROM order_items oi
JOIN products pr ON pr.id = oi.product_id
GROUP BY pr.name
ORDER BY sold DESC
LIMIT 5;
```
| name | sold |
|---|---|
| Футболка | 4 |
| Фонарик | 2 |
| Рюкзак | 2 |
| Куртка | 1 |
| Боди детское | 0 |

### 12. Пользователи без единого заказа
```sql
SELECT u.id, u.name
FROM users u
LEFT JOIN orders o ON o.user_id = u.id
WHERE o.id IS NULL;
```
| id | name |
|---|---|
| 5 | Мария |

### 13. Заказ «завис» в статусе new дольше суток
```sql
SELECT id, created_at
FROM orders
WHERE status = 'new' AND created_at < datetime('now', '-1 day');
```
| id | created_at |
|---|---|
| 106 | … |

### 14. Цена в позиции отличается от текущей цены товара (проверка, что цена фиксируется на момент заказа)
```sql
SELECT oi.order_id, pr.name, oi.price AS price_in_order, pr.price AS current_price
FROM order_items oi
JOIN products pr ON pr.id = oi.product_id
WHERE oi.price <> pr.price;
```
| order_id | name | price_in_order | current_price |
|---|---|---|---|
| 108 | Футболка | 12.99 | 15.99 |

### 15. Средний чек по пользователям с 3+ заказами
```sql
SELECT user_id, COUNT(*) AS orders_cnt, ROUND(AVG(total), 2) AS avg_total
FROM orders
GROUP BY user_id
HAVING COUNT(*) >= 3;
```
| user_id | orders_cnt | avg_total |
|---|---|---|
| 1 | 3 | 28.65 |

### 16. Количество заказов у каждого пользователя, включая тех, у кого заказов нет
```sql
SELECT u.name, COUNT(o.id) AS orders_count
FROM users u
LEFT JOIN orders o ON u.id = o.user_id
GROUP BY u.id, u.name;
```
| name | orders_count |
|---|---|
| Айгерим | 3 |
| Данияр | 2 |
| Ольга | 2 |
| Ержан | 1 |
| Мария | 0 |

### 17. Пользователи с суммой оплаченных и доставленных заказов больше 50
```sql
SELECT u.name, ROUND(SUM(o.total), 2) AS total_amount
FROM users u
JOIN orders o ON u.id = o.user_id
WHERE o.status IN ('paid', 'delivered')
GROUP BY u.id, u.name
HAVING SUM(o.total) > 50;
```
| name | total_amount |
|---|---|
| Айгерим | 85.96 |
| Данияр | 79.99 |

### 18. Заказы дороже среднего чека
```sql
SELECT id, total
FROM orders
WHERE total > (SELECT AVG(total) FROM orders);
```
| id | total |
|---|---|
| 101 | 39.98 |
| 103 | 29.99 |
| 104 | 49.99 |
| 105 | 30 |

### 19. Дата последнего заказа каждого пользователя, новые сверху
```sql
SELECT u.name, MAX(o.created_at) AS last_order_date
FROM users u
INNER JOIN orders o ON u.id = o.user_id
GROUP BY u.id, u.name
ORDER BY last_order_date DESC;
```
| name | last_order_date |
|---|---|
| Ольга | … |
| Айгерим | … |
| Данияр | … |
| Ержан | … |

### 20. Вторая по величине цена товара
```sql
SELECT MAX(price) AS second_highest_price
FROM products
WHERE price < (SELECT MAX(price) FROM products);
```
| second_highest_price |
|---|
| 29.99 |
