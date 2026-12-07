-- Учебная база интернет-магазина (SQLite).
-- В данные специально заложены дефекты, которые должны находить проверочные запросы из queries.sql.

CREATE TABLE users (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  phone TEXT NOT NULL,
  created_at TEXT NOT NULL
);

CREATE TABLE products (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  price NUMERIC NOT NULL,
  is_active INTEGER NOT NULL DEFAULT 1   -- 1 = в продаже, 0 = снят
);

CREATE TABLE orders (
  id INTEGER PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id),
  status TEXT NOT NULL,                  -- new / paid / delivered / cancelled
  total NUMERIC NOT NULL,
  created_at TEXT NOT NULL
);

CREATE TABLE order_items (
  id INTEGER PRIMARY KEY,
  order_id INTEGER NOT NULL REFERENCES orders(id),
  product_id INTEGER NOT NULL REFERENCES products(id),
  qty INTEGER NOT NULL,
  price NUMERIC NOT NULL                 -- цена на момент заказа
);

CREATE TABLE payments (
  id INTEGER PRIMARY KEY,
  order_id INTEGER NOT NULL REFERENCES orders(id),
  amount NUMERIC NOT NULL,
  status TEXT NOT NULL,                  -- success / failed
  paid_at TEXT
);

INSERT INTO users VALUES
  (1, 'Айгерим',  '+77010000001', datetime('now', '-60 days')),
  (2, 'Данияр',   '+77010000002', datetime('now', '-45 days')),
  (3, 'Ольга',    '+77010000003', datetime('now', '-30 days')),
  (4, 'Ержан',    '+77010000002', datetime('now', '-10 days')),  -- дефект: дубль телефона пользователя 2
  (5, 'Мария',    '+77010000005', datetime('now', '-3 days'));   -- без заказов

INSERT INTO products VALUES
  (1, 'Рюкзак',        29.99, 1),
  (2, 'Фонарик',        9.99, 1),
  (3, 'Футболка',      15.99, 1),
  (4, 'Куртка',        49.99, 0),   -- снята с продажи
  (5, 'Боди детское',   7.99, 1);

INSERT INTO orders VALUES
  (101, 1, 'delivered', 39.98, datetime('now', '-20 days')),
  (102, 1, 'paid',      15.99, datetime('now', '-5 days')),
  (103, 1, 'paid',      29.99, datetime('now', '-2 days')),
  (104, 2, 'paid',      49.99, datetime('now', '-4 days')),   -- дефект: оплачен, но успешного платежа нет
  (105, 2, 'paid',      30.00, datetime('now', '-3 days')),   -- дефект: total не равен сумме позиций (31.98)
  (106, 3, 'new',        9.99, datetime('now', '-2 days')),   -- дефект: «завис» в new дольше суток
  (107, 3, 'new',        0.00, datetime('now', '-1 hours')),  -- дефект: заказ без позиций
  (108, 4, 'delivered', 15.99, datetime('now', '-9 days'));

INSERT INTO order_items VALUES
  (1, 101, 1, 1, 29.99),
  (2, 101, 2, 1,  9.99),
  (3, 102, 3, 1, 15.99),
  (4, 103, 1, 1, 29.99),
  (5, 104, 4, 1, 49.99),   -- товар, снятый с продажи
  (6, 105, 3, 2, 15.99),
  (7, 106, 2, 1,  9.99),
  (8, 108, 3, 1, 12.99),   -- дефект: цена в заказе отличается от цены товара (15.99)
  (9, 108, 5, 0,  7.99);   -- дефект: количество 0

INSERT INTO payments VALUES
  (1, 101, 39.98, 'success', datetime('now', '-20 days')),
  (2, 102, 15.99, 'success', datetime('now', '-5 days')),
  (3, 103, 25.00, 'success', datetime('now', '-2 days')),   -- дефект: платёж меньше суммы заказа
  (4, 104, 49.99, 'failed',  datetime('now', '-4 days')),
  (5, 105, 30.00, 'success', datetime('now', '-3 days')),
  (6, 108, 15.99, 'success', datetime('now', '-9 days'));
