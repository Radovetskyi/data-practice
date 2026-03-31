import csv
import random
from dataclasses import dataclass, fields
from datetime import datetime, timedelta
from faker import Faker

fake = Faker('uk_UA')
random.seed(42)

# ── моделі ────────────────────────────────────────────────────────────────────

@dataclass
class Organization:
    organization_id: int
    name: str
    country: str
    created_at: str

@dataclass
class Subscription:
    subscription_id: int
    organization_id: int          # 1:1 → organizations
    plan: str                     # free | pro | enterprise
    started_at: str
    expires_at: str

@dataclass
class User:
    user_id: int
    organization_id: int          # N:1 → organizations
    name: str
    email: str
    role: str                     # admin | member | viewer
    created_at: str

@dataclass
class Project:
    project_id: int
    organization_id: int          # N:1 → organizations
    name: str
    status: str                   # active | archived
    created_at: str

@dataclass
class Task:
    task_id: int
    project_id: int               # N:1 → projects
    assignee_id: int              # N:1 → users
    title: str
    priority: str                 # low | medium | high
    status: str                   # todo | in_progress | done
    created_at: str
    due_date: str

@dataclass
class Comment:
    comment_id: int
    task_id: int                  # N:1 → tasks
    user_id: int                  # N:1 → users
    body: str
    created_at: str

# ── хелпери ───────────────────────────────────────────────────────────────────

def rand_date(start_year=2022, end_year=2024) -> str:
    start = datetime(start_year, 1, 1)
    end   = datetime(end_year, 12, 31)
    return (start + timedelta(days=random.randint(0, (end - start).days))).strftime("%Y-%m-%d")

def generate(n: int, factory) -> list:
    return [factory(i) for i in range(1, n + 1)]

def to_csv(filename: str, rows: list):
    if not rows:
        return
    with open(filename, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=[field.name for field in fields(rows[0])])
        w.writeheader()
        w.writerows([r.__dict__ for r in rows])
    print(f"✅  {filename}  ({len(rows)} rows)")

# ── генерація ─────────────────────────────────────────────────────────────────

N_ORGS    = 10
N_USERS   = 50
N_PROJECTS= 30
N_TASKS   = 200
N_COMMENTS= 400

organizations = generate(N_ORGS, lambda i: Organization(
    organization_id = i,
    name            = fake.company(),
    country         = random.choice(["Ukraine", "Poland", "Germany", "USA"]),
    created_at      = rand_date(2020, 2022),
))
org_ids = [o.organization_id for o in organizations]

subscriptions = generate(N_ORGS, lambda i: Subscription(
    subscription_id = i,
    organization_id = org_ids[i - 1],
    plan            = random.choice(["free", "pro", "enterprise"]),
    started_at      = rand_date(2020, 2022),
    expires_at      = rand_date(2023, 2025),
))

users = generate(N_USERS, lambda i: User(
    user_id         = i,
    organization_id = random.choice(org_ids),
    name            = fake.name(),
    email           = fake.email(),
    role            = random.choice(["admin", "member", "viewer"]),
    created_at      = rand_date(2021, 2023),
))
user_ids = [u.user_id for u in users]

projects = generate(N_PROJECTS, lambda i: Project(
    project_id      = i,
    organization_id = random.choice(org_ids),
    name            = fake.bs().title(),
    status          = random.choice(["active", "archived"]),
    created_at      = rand_date(2022, 2023),
))
project_ids = [p.project_id for p in projects]

tasks = generate(N_TASKS, lambda i: Task(
    task_id     = i,
    project_id  = random.choice(project_ids),
    assignee_id = random.choice(user_ids),
    title       = fake.sentence(nb_words=6).rstrip("."),
    priority    = random.choice(["low", "medium", "high"]),
    status      = random.choice(["todo", "in_progress", "done"]),
    created_at  = rand_date(2022, 2024),
    due_date    = rand_date(2023, 2025),
))
task_ids = [t.task_id for t in tasks]

comments = generate(N_COMMENTS, lambda i: Comment(
    comment_id  = i,
    task_id     = random.choice(task_ids),
    user_id     = random.choice(user_ids),
    body        = fake.sentence(nb_words=12),
    created_at  = rand_date(2022, 2024),
))

# ── збереження ────────────────────────────────────────────────────────────────

to_csv("data/organizations.csv", organizations)
to_csv("data/subscriptions.csv", subscriptions)
to_csv("data/users.csv",         users)
to_csv("data/projects.csv",      projects)
to_csv("data/tasks.csv",         tasks)
to_csv("data/comments.csv",      comments)