---
title: "Backing up and restoring a database"
parent: Databases
nav_order: 6
---

# Backing up and restoring a database

How to save a database to a file and load it back, on SQLite, MariaDB and PostgreSQL. Each one has a "dump" tool that writes the whole database out as SQL statements: the `CREATE TABLE`s and `INSERT`s that would rebuild it. Restoring means running that file again.

Every command below was tested by backing up the practice shop database, restoring it into a new, empty database and checking the row counts matched. The examples use `shop.db` (SQLite) and `sql_practice` (MariaDB and PostgreSQL), so swap in your own names.

## The short version

| | Back up | Restore |
|---|---|---|
| SQLite | `sqlite3 shop.db .dump > backup.sql` | `sqlite3 new.db < backup.sql` |
| MariaDB | `mariadb-dump --single-transaction --routines sql_practice > backup.sql` | `mariadb sql_restore < backup.sql` |
| PostgreSQL | `pg_dump -d sql_practice -f backup.sql` | `psql -d sql_restore -f backup.sql` |

Add `-u root -p` (MariaDB) or `-U postgres` (PostgreSQL) on Windows or wherever your login isn't the default one. The details follow.

## Before you start

- **Restore into a new, empty database** while you practice. Restoring over a database that still has its tables either fails with "already exists" errors or, if the dump drops tables first, replaces your data with no undo.
- **A backup you haven't restored is a guess.** Try restoring it once, somewhere harmless, and check a few counts with `SELECT COUNT(*) FROM ...`.
- **Keep a copy somewhere else.** A backup on the same phone or disk as the database is lost along with it. On Android, copy it to your Downloads folder (see [the end of this page](#copying-a-backup-off-your-phone)) and from there to a PC or cloud drive.
- **On Windows PowerShell, prefer the tool's own "write to file" option** (`.output` in SQLite, `-r` in MariaDB, `-f` in PostgreSQL) over `>`. In older Windows PowerShell, `>` can save the file in a different text encoding, and the restore then fails on the first line.

## SQLite

### Back up as SQL

```
sqlite3 shop.db .dump > shop-backup.sql
```

`.dump` writes the whole database as SQL. To write the file from inside SQLite instead (which also works in PowerShell):

```
sqlite3 shop.db
.output shop-backup.sql
.dump
.output stdout
.quit
```

You can dump just one table with `.dump products`.

### Back up as a copy of the database file

```
sqlite3 shop.db ".backup shop-copy.db"
```

`.backup` makes a ready-to-open copy of the database file. It's safe while the database is in use, unlike copying the file with `cp` or File Explorer: a plain file copy taken in the middle of a write can be a broken database. (`.restore shop-copy.db` copies it back over the open database.)

### Restore

```
sqlite3 restored.db < shop-backup.sql
```

Or, in PowerShell, where `<` doesn't work:

```
sqlite3 restored.db
.read shop-backup.sql
```

A file copy from `.backup` needs no restoring at all: just open it with `sqlite3 shop-copy.db`.

## MariaDB

### Back up

```
mariadb-dump --single-transaction --routines sql_practice > maria-backup.sql
```

- `--single-transaction` takes a consistent snapshot of InnoDB tables (the normal kind) without locking everyone else out while it runs.
- `--routines` includes stored procedures and functions, which are left out otherwise.
- `-r maria-backup.sql` (or `--result-file=maria-backup.sql`) writes the file directly instead of using `>`.

On Windows, add your login: `mariadb-dump -u root -p --single-transaction --routines sql_practice > maria-backup.sql`. On Termux you usually don't need it. On older installs the tool is called `mysqldump`; it's the same program under its old name.

The dump above holds the tables only, not the database itself, so you choose the name when you restore. If you'd rather the file make the database for you, use `--databases sql_practice`, which adds `CREATE DATABASE` and `USE` lines. For every database on the server, use `--all-databases`.

### Restore

```
mariadb -e "CREATE DATABASE sql_restore"
mariadb sql_restore < maria-backup.sql
```

In PowerShell, run `mariadb -u root -p sql_restore`, then `source C:/path/to/maria-backup.sql` at the prompt (forward slashes in the path).

New MariaDB versions start the dump with a line like `/*M!999999\- enable the sandbox mode */`. Older MariaDB clients and MySQL's client don't understand it, so restore with a current `mariadb` client.

## PostgreSQL

### Back up as SQL

```
pg_dump -U postgres -d sql_practice -f pg-backup.sql
```

`pg_dump` gives a consistent snapshot and doesn't block other people using the database while it runs. Like MariaDB's default, it backs up one database's contents, not the database itself.

### Restore

```
createdb -U postgres sql_restore
psql -U postgres -d sql_restore -f pg-backup.sql
```

The `setval` lines psql prints while restoring are normal: they set the automatic id counters back to where they were, so the next new row gets the next free id.

### The custom format (smaller, more flexible)

```
pg_dump -U postgres -Fc -d sql_practice -f pg-backup.dump
createdb -U postgres sql_restore2
pg_restore -U postgres -d sql_restore2 pg-backup.dump
```

`-Fc` writes a compressed archive instead of plain SQL. It can't be run with `psql`; use `pg_restore`, which can also restore a single table (`-t products`) or drop and recreate objects that already exist (`--clean --if-exists`).

### On Termux

Termux's PostgreSQL uses your Termux user as the main login, so leave out `-U postgres`. Start the server first:

```
pg_ctl -D $PREFIX/var/lib/postgresql start
pg_dump -d sql_practice -f pg-backup.sql
```

## Copying a backup off your phone

Termux's home folder is private to Termux. To put a backup where other apps (and your PC, over USB) can see it:

```
termux-setup-storage
cp shop-backup.sql ~/storage/downloads/
```

`termux-setup-storage` asks once for permission to use your phone's storage, then makes `~/storage`, with `downloads` pointing at your Downloads folder. To bring a file back the other way, `cp ~/storage/downloads/shop-backup.sql .`

## Sources

- [SQLite: Command Line Shell](https://sqlite.org/cli.html) (`.dump`, `.output`, `.backup`, `.restore`, `.read`)
- [SQLite: How To Corrupt An SQLite Database File](https://www.sqlite.org/howtocorrupt.html) (why a plain file copy during a write is risky)
- [MariaDB: mariadb-dump](https://mariadb.com/docs/server/clients-and-utilities/backup-restore-and-import-clients/mariadb-dump)
- [MariaDB: Restoring Data from Dump Files Guide](https://mariadb.com/docs/server/mariadb-quickstart-guides/mariadb-restore-guide)
- [PostgreSQL: SQL Dump](https://www.postgresql.org/docs/current/backup-dump.html)
- [PostgreSQL: pg_dump](https://www.postgresql.org/docs/current/app-pgdump.html)
- [PostgreSQL: pg_restore](https://www.postgresql.org/docs/current/app-pgrestore.html)
