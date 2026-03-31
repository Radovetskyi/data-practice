import clickhouse_connect

# ── підключення ───────────────────────────────────────────────────────────────

client = clickhouse_connect.get_client(
    host     = "localhost",
    port     = 8123,
    username = "default",
    password = "admin",
    database = "saas_db",
)

print("✅  Connected to ClickHouse:", client.server_version)

# ── створення таблиць ─────────────────────────────────────────────────────────

client.command("""
CREATE TABLE IF NOT EXISTS organizations (
    organization_id  UInt32,
    name             String,
    country          String,
    created_at       Date
) ENGINE = MergeTree()
ORDER BY organization_id
""")

client.command("""
CREATE TABLE IF NOT EXISTS subscriptions (
    subscription_id  UInt32,
    organization_id  UInt32,
    plan             Enum8('free'=1, 'pro'=2, 'enterprise'=3),
    started_at       Date,
    expires_at       Date
) ENGINE = MergeTree()
ORDER BY subscription_id
""")

client.command("""
CREATE TABLE IF NOT EXISTS users (
    user_id          UInt32,
    organization_id  UInt32,
    name             String,
    email            String,
    role             Enum8('admin'=1, 'member'=2, 'viewer'=3),
    created_at       Date
) ENGINE = MergeTree()
ORDER BY user_id
""")

client.command("""
CREATE TABLE IF NOT EXISTS projects (
    project_id       UInt32,
    organization_id  UInt32,
    name             String,
    status           Enum8('active'=1, 'archived'=2),
    created_at       Date
) ENGINE = MergeTree()
ORDER BY project_id
""")

client.command("""
CREATE TABLE IF NOT EXISTS tasks (
    task_id      UInt32,
    project_id   UInt32,
    assignee_id  UInt32,
    title        String,
    priority     Enum8('low'=1, 'medium'=2, 'high'=3),
    status       Enum8('todo'=1, 'in_progress'=2, 'done'=3),
    created_at   Date,
    due_date     Date
) ENGINE = MergeTree()
ORDER BY task_id
""")

client.command("""
CREATE TABLE IF NOT EXISTS comments (
    comment_id  UInt32,
    task_id     UInt32,
    user_id     UInt32,
    body        String,
    created_at  Date
) ENGINE = MergeTree()
ORDER BY comment_id
""")

print("✅  Tables created")

# ── завантаження даних із CSV ─────────────────────────────────────────────────

import csv
from datetime import date

def load_csv(table: str, filepath: str):
    def cast(v):
        try:
            return date.fromisoformat(v)
        except (ValueError, TypeError):
            return v

    with open(filepath, encoding="utf-8") as f:
        rows = list(csv.DictReader(f))
    client.insert(table, [[cast(v) for v in r.values()] for r in rows],
                  column_names=list(rows[0].keys()))
    print(f"✅  {table}: {len(rows)} rows inserted")

load_csv("organizations", "data/organizations.csv")
load_csv("subscriptions", "data/subscriptions.csv")
load_csv("users",         "data/users.csv")
load_csv("projects",      "data/projects.csv")
load_csv("tasks",         "data/tasks.csv")
load_csv("comments",      "data/comments.csv")

# ── перевірка ─────────────────────────────────────────────────────────────────

for table in ["organizations", "subscriptions", "users", "projects", "tasks", "comments"]:
    result = client.query(f"SELECT count() FROM {table}")
    print(f"   {table}: {result.first_row[0]} rows")