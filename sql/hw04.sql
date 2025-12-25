
-- =========================================
-- P1. Створення БД та таблиць (LibraryManagement)
-- =========================================
CREATE DATABASE IF NOT EXISTS LibraryManagement;
USE LibraryManagement;

CREATE TABLE IF NOT EXISTS authors (
  author_id INT AUTO_INCREMENT PRIMARY KEY,
  author_name VARCHAR(255)
);

CREATE TABLE IF NOT EXISTS genres (
  genre_id INT AUTO_INCREMENT PRIMARY KEY,
  genre_name VARCHAR(255)
);

CREATE TABLE IF NOT EXISTS books (
  book_id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(255),
  publication_year YEAR,
  author_id INT,
  genre_id INT,
  FOREIGN KEY (author_id) REFERENCES authors(author_id),
  FOREIGN KEY (genre_id) REFERENCES genres(genre_id)
);

CREATE TABLE IF NOT EXISTS users (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(255),
  email VARCHAR(255)
);

CREATE TABLE IF NOT EXISTS borrowed_books (
  borrow_id INT AUTO_INCREMENT PRIMARY KEY,
  book_id INT,
  user_id INT,
  borrow_date DATE,
  return_date DATE,
  FOREIGN KEY (book_id) REFERENCES books(book_id),
  FOREIGN KEY (user_id) REFERENCES users(user_id)
);

-- =========================================
-- P2. Заповнення таблиць тестовими даними (1-2 рядки)
-- =========================================
INSERT INTO authors (author_name) VALUES ('George Orwell'), ('J. K. Rowling');

INSERT INTO genres (genre_name) VALUES ('Dystopian'), ('Fantasy');

INSERT INTO books (title, publication_year, author_id, genre_id)
VALUES ('1984', 1949, 1, 1),
       ('Harry Potter', 1997, 2, 2);

INSERT INTO users (username, email)
VALUES ('ivan_petrenko', 'ivan@email.com'),
       ('olena_koval', 'olena@email.com');

INSERT INTO borrowed_books (book_id, user_id, borrow_date, return_date)
VALUES (1, 1, '2024-01-10', '2024-01-20'),
       (2, 2, '2024-02-01', NULL);

-- (перевірка, можна робити скріни)
SELECT * FROM authors;
SELECT * FROM genres;
SELECT * FROM books;
SELECT * FROM users;
SELECT * FROM borrowed_books;

-- =========================================
-- P3. JOIN усіх таблиць з БД goit_rdb_hw_03 (з теми 3)
-- =========================================
USE goit_rdb_hw_03;

SELECT
  od.order_id,
  o.date AS order_date,
  c.name AS customer_name,
  e.first_name AS employee_first_name,
  e.last_name AS employee_last_name,
  sh.name AS shipper_name,
  p.name AS product_name,
  cat.name AS category_name,
  s.name AS supplier_name,
  od.quantity,
  p.price
FROM order_details od
INNER JOIN orders o       ON od.order_id = o.id
INNER JOIN customers c    ON o.customer_id = c.id
INNER JOIN products p     ON od.product_id = p.id
INNER JOIN categories cat ON p.category_id = cat.id
INNER JOIN employees e    ON o.employee_id = e.employee_id
INNER JOIN shippers sh    ON o.shipper_id = sh.id
INNER JOIN suppliers s    ON p.supplier_id = s.id;

-- =========================================
-- P4. Запити за умовою
-- =========================================

-- 4.1 Скільки рядків отримали (COUNT) для INNER JOIN
SELECT COUNT(*) AS total_rows
FROM order_details od
INNER JOIN orders o       ON od.order_id = o.id
INNER JOIN customers c    ON o.customer_id = c.id
INNER JOIN products p     ON od.product_id = p.id
INNER JOIN categories cat ON p.category_id = cat.id
INNER JOIN employees e    ON o.employee_id = e.employee_id
INNER JOIN shippers sh    ON o.shipper_id = sh.id
INNER JOIN suppliers s    ON p.supplier_id = s.id;

-- 4.2 Замінити декілька INNER на LEFT/RIGHT і подивитися кількість
SELECT COUNT(*) AS total_rows
FROM order_details od
LEFT JOIN orders o        ON od.order_id = o.id
LEFT JOIN customers c     ON o.customer_id = c.id
LEFT JOIN products p      ON od.product_id = p.id
LEFT JOIN categories cat  ON p.category_id = cat.id
LEFT JOIN employees e     ON o.employee_id = e.employee_id
LEFT JOIN shippers sh     ON o.shipper_id = sh.id
LEFT JOIN suppliers s     ON p.supplier_id = s.id;

-- ВІДПОВІДЬ (пояснення різниці) :
-- Якщо INNER JOIN — в результат потрапляють тільки ті рядки, де є відповідність у ВСІХ приєднаних таблицях.
-- Якщо LEFT JOIN — зберігаються ВСІ рядки з лівої таблиці (тут order_details), навіть якщо в інших таблицях немає відповідності.
-- Тому кількість рядків може зрости або залишитись такою ж. Поля з “відсутніх” таблиць будуть NULL.

-- 4.3 На основі запита з пункту 3: тільки ті рядки, де employee_id > 3 та <= 10
SELECT
  od.order_id,
  o.date AS order_date,
  c.name AS customer_name,
  e.employee_id,
  e.first_name,
  e.last_name,
  sh.name AS shipper_name,
  p.name AS product_name,
  cat.name AS category_name,
  s.name AS supplier_name,
  od.quantity,
  p.price
FROM order_details od
INNER JOIN orders o       ON od.order_id = o.id
INNER JOIN customers c    ON o.customer_id = c.id
INNER JOIN products p     ON od.product_id = p.id
INNER JOIN categories cat ON p.category_id = cat.id
INNER JOIN employees e    ON o.employee_id = e.employee_id
INNER JOIN shippers sh    ON o.shipper_id = sh.id
INNER JOIN suppliers s    ON p.supplier_id = s.id
WHERE e.employee_id > 3 AND e.employee_id <= 10;

-- 4.4 Згрупувати за category_name, порахувати рядки, AVG(quantity)
SELECT
  cat.name AS category_name,
  COUNT(*) AS rows_in_group,
  AVG(od.quantity) AS avg_quantity
FROM order_details od
INNER JOIN orders o       ON od.order_id = o.id
INNER JOIN products p     ON od.product_id = p.id
INNER JOIN categories cat ON p.category_id = cat.id
INNER JOIN employees e    ON o.employee_id = e.employee_id
WHERE e.employee_id > 3 AND e.employee_id <= 10
GROUP BY cat.name;

-- 4.5 Відфільтрувати рядки, де avg_quantity > 21 (HAVING)
SELECT
  cat.name AS category_name,
  COUNT(*) AS rows_in_group,
  AVG(od.quantity) AS avg_quantity
FROM order_details od
INNER JOIN orders o       ON od.order_id = o.id
INNER JOIN products p     ON od.product_id = p.id
INNER JOIN categories cat ON p.category_id = cat.id
INNER JOIN employees e    ON o.employee_id = e.employee_id
WHERE e.employee_id > 3 AND e.employee_id <= 10
GROUP BY cat.name
HAVING AVG(od.quantity) > 21;

-- 4.6 Відсортувати за спаданням кількості рядків
SELECT
  cat.name AS category_name,
  COUNT(*) AS rows_in_group,
  AVG(od.quantity) AS avg_quantity
FROM order_details od
INNER JOIN orders o       ON od.order_id = o.id
INNER JOIN products p     ON od.product_id = p.id
INNER JOIN categories cat ON p.category_id = cat.id
INNER JOIN employees e    ON o.employee_id = e.employee_id
WHERE e.employee_id > 3 AND e.employee_id <= 10
GROUP BY cat.name
HAVING AVG(od.quantity) > 21
ORDER BY rows_in_group DESC;

-- 4.7 Вивести 4 рядки з пропущеним першим (OFFSET 1)
SELECT
  cat.name AS category_name,
  COUNT(*) AS rows_in_group,
  AVG(od.quantity) AS avg_quantity
FROM order_details od
INNER JOIN orders o       ON od.order_id = o.id
INNER JOIN products p     ON od.product_id = p.id
INNER JOIN categories cat ON p.category_id = cat.id
INNER JOIN employees e    ON o.employee_id = e.employee_id
WHERE e.employee_id > 3 AND e.employee_id <= 10
GROUP BY cat.name
HAVING AVG(od.quantity) > 21
ORDER BY rows_in_group DESC
LIMIT 4 OFFSET 1;
