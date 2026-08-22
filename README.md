# FitZone Gym Management System — Database Project

A relational database design and PL/pgSQL implementation for a gym management system, built in PostgreSQL. The project covers full schema normalization, DML operations, access control, and procedural database logic (functions, procedures, triggers, and exception handling).

## Overview

FitZone models a real-world gym's core operations: managing members, trainers, class categories, classes, scheduled sessions, and member bookings — including ratings and feedback for each session attended.

## Schema

The database consists of 6 core tables:

| Table | Description |
|---|---|
| `members` | Gym members, including contact info, status, and loyalty tracking |
| `trainers` | Trainers, with a self-referencing `mentor_id` for mentorship relationships |
| `categories` | Class categories (e.g., Yoga, Cardio, Boxing) |
| `classes` | Classes, each belonging to one category |
| `sessions` | Scheduled instances of a class, led by a specific trainer |
| `bookings` | Resolves the many-to-many relationship between members and sessions, storing ratings and comments |

## Key Design Decisions

- **Normalization**: Schema is normalized to 3NF — no repeating groups, no partial or transitive dependencies.
- **Self-referencing relationship**: `trainers.mentor_id` links a trainer to their mentor (also a trainer).
- **Junction table**: `bookings` resolves the M:N relationship between `members` and `sessions`.
- **Data integrity**: Enforced through `PRIMARY KEY`, `FOREIGN KEY` (with appropriate `ON DELETE` behavior), `UNIQUE`, `NOT NULL`, and `CHECK` constraints throughout.

## Features Implemented

- **DDL**: Full table definitions with constraints and `GENERATED ALWAYS AS IDENTITY` primary keys
- **DML**: Realistic seed data, JOINs, aggregations, subqueries
- **DCL**: Role-based access control (`readonly_user`, `manager_user`) with `GRANT` / `REVOKE`
- **PL/pgSQL**:
  - Anonymous blocks with `DECLARE` / `BEGIN` / `EXCEPTION` / `END`
  - `%TYPE` and `RECORD` variables
  - Control flow (`IF/ELSIF/ELSE`, `FOR`, `WHILE` loops)
  - Reusable **functions** (e.g., `get_member_full_name`, `get_average_rating_by_trainer`)
  - **Procedures** (e.g., `add_new_booking`, `update_member_status`)
  - **Explicit cursors** for row-by-row processing
  - **Named exception handling** (`unique_violation`, `foreign_key_violation`, `OTHERS`)
  - **Triggers**: validation, business rules, and audit logging

## How to Run

1. Create a new PostgreSQL database:
```sql
   CREATE DATABASE fitzone_db;
```
2. Run the script:
```bash
   psql -d fitzone_db -f fitzone-gym-management-db.sql
```

## Tech Stack

- PostgreSQL
- PL/pgSQL

## Author

**Aseel Zreigat**
