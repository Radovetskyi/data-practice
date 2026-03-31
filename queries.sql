-- ═══════════════════════════════════════════════════════════════
-- Запуск: clickhouse-client/clickhouse multiline --multiline
-- ═══════════════════════════════════════════════════════════════


-- ── 1. DATABASE ──────────────────────────────────────────────────

CREATE DATABASE IF NOT EXISTS saas_db;

USE saas_db;

SHOW DATABASES;
SHOW TABLES;


-- ── 2. DDL — створення таблиць ───────────────────────────────────

CREATE TABLE organizations (
    organization_id  UInt32,
    name             String,
    country          String,
    created_at       Date
) ENGINE = MergeTree()
ORDER BY organization_id;

CREATE TABLE subscriptions (
    subscription_id  UInt32,
    organization_id  UInt32,
    plan             Enum8('free'=1, 'pro'=2, 'enterprise'=3),
    started_at       Date,
    expires_at       Date
) ENGINE = MergeTree()
ORDER BY subscription_id;

CREATE TABLE users (
    user_id          UInt32,
    organization_id  UInt32,
    name             String,
    email            String,
    role             Enum8('admin'=1, 'member'=2, 'viewer'=3),
    created_at       Date
) ENGINE = MergeTree()
ORDER BY user_id;

CREATE TABLE projects (
    project_id       UInt32,
    organization_id  UInt32,
    name             String,
    status           Enum8('active'=1, 'archived'=2),
    created_at       Date
) ENGINE = MergeTree()
ORDER BY project_id;

CREATE TABLE tasks (
    task_id      UInt32,
    project_id   UInt32,
    assignee_id  UInt32,
    title        String,
    priority     Enum8('low'=1, 'medium'=2, 'high'=3),
    status       Enum8('todo'=1, 'in_progress'=2, 'done'=3),
    created_at   Date,
    due_date     Date
) ENGINE = MergeTree()
ORDER BY task_id;

CREATE TABLE comments (
    comment_id  UInt32,
    task_id     UInt32,
    user_id     UInt32,
    body        String,
    created_at  Date
) ENGINE = MergeTree()
ORDER BY comment_id;

-- перевірити що таблиці створились
SHOW TABLES;

-- подивитися схему
DESCRIBE TABLE tasks;


-- ── 3. INSERT — внесення даних ───────────────────────────────────

INSERT INTO organizations VALUES
    (1, 'Universum Tech',   'Ukraine', '2021-03-01'),
    (2, 'Nova Systems',     'Poland',  '2020-11-15'),
    (3, 'DataFlow GmbH',    'Germany', '2022-01-10'),
    (4, 'Startup Hub USA',  'USA',     '2021-07-20'),
    (5, 'Kyiv Digital',     'Ukraine', '2023-02-05');

INSERT INTO subscriptions VALUES
    (1, 1, 'enterprise', '2021-03-01', '2025-03-01'),
    (2, 2, 'pro',        '2020-11-15', '2024-11-15'),
    (3, 3, 'pro',        '2022-01-10', '2024-01-10'),
    (4, 4, 'free',       '2021-07-20', '2023-07-20'),
    (5, 5, 'free',       '2023-02-05', '2024-02-05');

INSERT INTO users VALUES
    (1, 1, 'Олексій Коваль',    'koval@universum.tech',  'admin',  '2021-03-02'),
    (2, 1, 'Марія Шевченко',    'shevch@universum.tech', 'member', '2021-04-10'),
    (3, 1, 'Дмитро Бойко',      'boyko@universum.tech',  'member', '2021-05-15'),
    (4, 2, 'Anna Kowalski',     'anna@nova.pl',          'admin',  '2020-11-20'),
    (5, 2, 'Piotr Nowak',       'piotr@nova.pl',         'viewer', '2021-01-08'),
    (6, 3, 'Klaus Müller',      'klaus@dataflow.de',     'admin',  '2022-01-12'),
    (7, 4, 'John Smith',        'john@startuphub.com',   'member', '2021-08-01'),
    (8, 5, 'Ірина Мельник',     'iryna@kyivdigital.ua',  'admin',  '2023-02-10');

INSERT INTO projects VALUES
    (1, 1, 'Platform Relaunch',  'active',   '2022-01-05'),
    (2, 1, 'Analytics Dashboard','active',   '2022-06-01'),
    (3, 2, 'Mobile App v2',      'active',   '2021-09-15'),
    (4, 3, 'Data Migration',     'archived', '2022-03-01'),
    (5, 4, 'MVP Launch',         'active',   '2021-10-01'),
    (6, 5, 'CRM Integration',    'active',   '2023-03-01');

INSERT INTO tasks VALUES
    (1,  1, 1, 'Redesign landing page',        'high',   'done',        '2022-01-10', '2022-02-01'),
    (2,  1, 2, 'Write API documentation',      'medium', 'in_progress', '2022-01-15', '2022-03-01'),
    (3,  1, 3, 'Set up CI/CD pipeline',        'high',   'todo',        '2022-02-01', '2022-04-01'),
    (4,  2, 1, 'Build revenue chart',          'medium', 'in_progress', '2022-06-05', '2022-07-01'),
    (5,  2, 2, 'Integrate ClickHouse',         'high',   'todo',        '2022-06-10', '2022-08-01'),
    (6,  3, 4, 'Fix login bug on iOS',         'high',   'done',        '2021-10-01', '2021-10-15'),
    (7,  3, 5, 'Add push notifications',       'low',    'todo',        '2021-11-01', '2022-01-01'),
    (8,  4, 6, 'Migrate users table',          'high',   'done',        '2022-03-05', '2022-03-20'),
    (9,  5, 7, 'Create onboarding flow',       'medium', 'in_progress', '2021-10-10', '2021-12-01'),
    (10, 6, 8, 'Connect CRM API',             'high',   'todo',        '2023-03-05', '2023-05-01');

INSERT INTO comments VALUES
    (1, 1, 2, 'Looks great, approved for staging.',  '2022-01-20'),
    (2, 1, 3, 'Need to check mobile breakpoints.',   '2022-01-22'),
    (3, 2, 1, 'Draft is ready, please review.',      '2022-02-01'),
    (4, 5, 2, 'ClickHouse client installed locally.','2022-06-12'),
    (5, 6, 4, 'Bug reproduced on iPhone 13.',        '2021-10-03'),
    (6, 9, 7, 'Mockups sent to designer.',           '2021-10-15'),
    (7, 3, 1, 'Pipeline failing on deploy step.',    '2022-02-10'),
    (8, 4, 2, 'Chart looks good in dark mode too.',  '2022-06-20');

-- перевірити кількість рядків у кожній таблиці
SELECT 'organizations' AS tbl, count() AS cnt FROM organizations
UNION ALL SELECT 'subscriptions', count() FROM subscriptions
UNION ALL SELECT 'users',         count() FROM users
UNION ALL SELECT 'projects',      count() FROM projects
UNION ALL SELECT 'tasks',         count() FROM tasks
UNION ALL SELECT 'comments',      count() FROM comments;


-- ── 4. SELECT — базові запити ────────────────────────────────────

SELECT * FROM organizations;

SELECT * FROM tasks LIMIT 5;

-- задачі з високим пріоритетом
SELECT task_id, title, status
FROM tasks
WHERE priority = 'high'
ORDER BY created_at DESC;

-- кількість задач по статусу
SELECT status, count() AS cnt
FROM tasks
GROUP BY status
ORDER BY cnt DESC;

-- користувачі організації Universum Tech
SELECT name, email, role
FROM users
WHERE organization_id = 1;


-- ── 5. JOIN ──────────────────────────────────────────────────────

-- задачі з іменем виконавця та назвою проєкту
SELECT
    t.task_id,
    t.title,
    t.priority,
    t.status,
    u.name  AS assignee,
    p.name  AS project
FROM tasks t
JOIN users    u ON t.assignee_id = u.user_id
JOIN projects p ON t.project_id  = p.project_id;

-- організації з планом підписки
SELECT
    o.name     AS org,
    o.country,
    s.plan,
    s.expires_at
FROM organizations o
JOIN subscriptions s ON o.organization_id = s.organization_id;


-- ── 6. DDL — зміна структури ─────────────────────────────────────

-- додати колонку
ALTER TABLE tasks ADD COLUMN updated_at Date DEFAULT today();

DESCRIBE TABLE tasks;

-- перейменувати колонку
ALTER TABLE tasks RENAME COLUMN updated_at TO modified_at;

-- видалити колонку
ALTER TABLE tasks DROP COLUMN modified_at;

-- видалити всі дані (структура залишається)
TRUNCATE TABLE comments;

SELECT count() FROM comments;  -- 0

INSERT INTO comments VALUES
    (1, 1, 2, 'Looks great, approved for staging.',  '2022-01-20'),
    (2, 1, 3, 'Need to check mobile breakpoints.',   '2022-01-22'),
    (3, 2, 1, 'Draft is ready, please review.',      '2022-02-01'),
    (4, 5, 2, 'ClickHouse client installed locally.','2022-06-12'),
    (5, 6, 4, 'Bug reproduced on iPhone 13.',        '2021-10-03'),
    (6, 9, 7, 'Mockups sent to designer.',           '2021-10-15'),
    (7, 3, 1, 'Pipeline failing on deploy step.',    '2022-02-10'),
    (8, 4, 2, 'Chart looks good in dark mode too.',  '2022-06-20');


-- ── 7. UPDATE / DELETE ───────────────────────────────────────────

-- у ClickHouse UPDATE і DELETE — це ALTER TABLE мутації

-- перевірити до зміни
SELECT task_id, status FROM tasks WHERE task_id = 3;

-- оновити статус
ALTER TABLE tasks UPDATE status = 'done' WHERE task_id = 3;

-- перевірити після (мутація асинхронна, може зайняти секунду)
SELECT task_id, status FROM tasks WHERE task_id = 3;

-- видалити задачу
ALTER TABLE tasks DELETE WHERE task_id = 10;

SELECT count() FROM tasks;  -- було 10, стало 9


-- ── 8. DCL — права доступу ───────────────────────────────────────

-- створити користувача
CREATE USER analyst IDENTIFIED BY 'pass123';

-- надати права тільки на читання
GRANT SELECT ON saas_db.* TO analyst;

-- перевірити права
SHOW GRANTS FOR analyst;

-- розширити права
GRANT INSERT ON saas_db.* TO analyst;

-- забрати права
REVOKE INSERT ON saas_db.* FROM analyst;

-- видалити користувача
DROP USER analyst;


-- ── 9. ТРАНЗАКЦІЇ — важлива примітка ────────────────────────────
-- ClickHouse не підтримує класичні COMMIT / ROLLBACK транзакції.
-- Це свідомий архітектурний вибір: максимальна швидкість запису
-- і читання великих обсягів даних важливіша за транзакційність.
--
-- Якщо потрібні ACID-транзакції → PostgreSQL / MySQL (OLTP).
-- ClickHouse — це OLAP: аналітика, агрегації, мільярди рядків.


--- DROP

DROP TABLE IF EXISTS comments;
DROP TABLE IF EXISTS tasks;
DROP TABLE IF EXISTS projects;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS subscriptions;
DROP TABLE IF EXISTS organizations;

DROP DATABASE IF EXISTS saas_db;