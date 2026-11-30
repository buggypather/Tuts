---
title: "SQLite vs PostgreSQL vs MariaDB"
parent: Databases
nav_order: 1
---

# SQLite vs PostgreSQL vs MariaDB

A quick guide for choosing a database, with the catches each one has and what ships on each system.

## Short version

| Use case | Pick |
|---|---|
| Data inside an app (Android, iOS, desktop) | SQLite |
| A server many users or apps talk to | PostgreSQL |
| Software that expects MySQL (WordPress, many PHP apps) | MariaDB |

## What each one is

- **SQLite:** a library, not a server. The whole database is one file, and the app reads and writes it directly.
- **PostgreSQL:** a server. Clients connect over a network port (5432 by default). Strict, standards-focused, very feature-rich.
- **MariaDB:** a server, a community fork of MySQL. Clients connect on port 3306 by default. Mostly a drop-in replacement for MySQL.

## Caveats

### SQLite

- **One writer at a time.** Many readers are fine, but writes take turns. Turn on WAL mode (`PRAGMA journal_mode=WAL;`) to make reads and writes clash less.
- **Loose types by default.** A column declared `INTEGER` will accept text. Use `STRICT` tables (SQLite 3.37+) if you want types enforced.
- **Foreign keys are off by default.** Run `PRAGMA foreign_keys = ON;` on every connection.
- **Limited `ALTER TABLE`.** Some changes, like changing a column's type, mean making a new table and copying the data over.
- **No users or permissions.** Anyone who can read the file can read the database.
- **Not for network use.** Don't put the file on a network share with many machines writing to it.
- **No built-in date type.** Dates are stored as text, numbers or Julian days, and you handle them with date functions.

### PostgreSQL

- **Heavier to run.** It's a server process with its own memory use and tuning settings, which is overkill inside a phone app.
- **Strict.** It won't quietly convert types or accept bad dates. That's good for data quality, but it rejects queries MariaDB would let through.
- **Case rules.** Unquoted names are folded to lowercase, and `"MyTable"` with quotes is a different name from `MyTable`.
- **Upgrades take a step.** Moving between major versions needs `pg_upgrade` or a dump and restore.
- **Connections are costly.** Each connection is a process, so busy apps use a pooler such as PgBouncer.
- **VACUUM.** Deleted and updated rows leave dead space that autovacuum cleans up. It usually runs on its own, but very busy tables may need tuning.

### MariaDB

- **Lenient by default in older setups.** Without strict SQL mode it may truncate long text or accept bad values with only a warning. Check that `sql_mode` includes `STRICT_TRANS_TABLES`.
- **Drifting from MySQL.** Newer MySQL and MariaDB features differ (JSON handling, some functions, replication), so "MySQL compatible" isn't 100%.
- **Storage engines matter.** Use InnoDB for normal tables. Others, like MyISAM or Aria, don't support transactions or foreign keys the same way.
- **`utf8` is not full UTF-8.** Use `utf8mb4` so emoji and all characters fit.
- **Fewer advanced features than Postgres.** Window functions and CTEs exist, but things like partial indexes and rich JSON indexing are more limited.
- **Root login quirks on Linux and Termux.** `root` often logs in only through the system's own root user (unix_socket), so make a separate user with a password for apps.

## What's on each system by default

"Built in" means it ships with the system with nothing to install.

| System | SQLite | PostgreSQL | MariaDB |
|---|---|---|---|
| Android | Built in (the app API; Room uses it) | Not included | Not included |
| iOS / iPadOS | Built in (Core Data and SwiftData use it) | Not included | Not included |
| macOS | Built in, including the `sqlite3` command | Install it: Postgres.app or Homebrew | Install it: Homebrew |
| Windows 10/11 | The library ships with Windows, but there's no `sqlite3` command. Download it from sqlite.org or use `winget` | Install it: the official installer, which includes pgAdmin | Install it: the official MSI installer |
| Linux (desktop and server) | Library almost always present. Add the `sqlite3` command with the package manager if it's missing | One package away (`postgresql`), not installed by default | One package away (`mariadb-server`), and the default "MySQL" on Debian, Ubuntu, Fedora and others |
| Termux on Android | `pkg install sqlite` | `pkg install postgresql` | `pkg install mariadb` |

## Rule of thumb for apps

A phone or desktop app should keep its own data in SQLite. If it needs shared data, it talks to an API on a server, and that server talks to PostgreSQL or MariaDB. Never put database passwords inside an app you hand out.
