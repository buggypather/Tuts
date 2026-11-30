---
title: "SQLite in Termux in 5 minutes"
parent: Databases
nav_order: 7
---

# SQLite in Termux in 5 minutes

The quickest way to start practicing SQL on an Android phone. SQLite needs no server, no user names and no passwords: a database is a single file, and you're typing queries a minute after installing it.

## What you need

- [Termux](https://f-droid.org/packages/com.termux/) from F-Droid or from its [GitHub releases](https://github.com/termux/termux-app). The Google Play build is marked experimental, and Termux's own page recommends the F-Droid or GitHub build for most users.

## 1. Install SQLite (1 minute)

```
pkg update
pkg install sqlite
```

Answer `y` if it asks. Check it worked with `sqlite3 --version`.

## 2. Open a database (10 seconds)

```
sqlite3 notes.db
```

If `notes.db` doesn't exist, SQLite creates it. The prompt changes to `sqlite>`. Commands that start with a dot, like `.quit`, are for the SQLite program itself; everything else is SQL and ends with a semicolon.

If you press Enter and only see `...>`, SQLite is waiting for the rest of a statement. Type `;` and Enter.

## 3. Make the output readable (10 seconds)

```
.mode box
.headers on
```

Results now show as a table with column names instead of values separated by `|`. If `.mode box` gives an error, your SQLite is older than 3.33; use `.mode column` instead.

## 4. Create a table (1 minute)

```sql
CREATE TABLE notes (
  id         INTEGER PRIMARY KEY,
  written_on TEXT NOT NULL DEFAULT (date('now')),
  body       TEXT NOT NULL
);
```

- `INTEGER PRIMARY KEY` numbers each new row for you.
- `DEFAULT (date('now'))` fills in today's date when you don't give one. SQLite has no special date type; dates are stored as text like `2026-11-30`, which still sorts correctly.

## 5. Add, read, change and delete rows (2 minutes)

```sql
INSERT INTO notes (body) VALUES ('Installed SQLite in Termux');
INSERT INTO notes (body) VALUES ('Learned SELECT'), ('Learned WHERE');

SELECT * FROM notes;

UPDATE notes SET body = 'Learned SELECT and ORDER BY' WHERE id = 2;
DELETE FROM notes WHERE id = 3;

SELECT * FROM notes;
```

Always put a `WHERE` on `UPDATE` and `DELETE`. Without one, they change or delete every row in the table, and there's no undo.

## 6. Look around and leave (30 seconds)

```
.tables
.schema notes
.quit
```

`.tables` lists the tables, and `.schema notes` shows the `CREATE TABLE` statement. Everything is already saved in `notes.db`; there's no separate save step. Next time, `sqlite3 notes.db` opens it again.

You're done. The rest is optional.

## Keep your settings

To get `.mode box` and `.headers on` every time, put them in a file called `.sqliterc` in your home folder. SQLite reads it when it starts:

```
echo ".mode box" >> ~/.sqliterc
echo ".headers on" >> ~/.sqliterc
```

## Practice on a bigger database

The other articles in this section use a small shop database. To load it in Termux, download [shop-sqlite.sql](downloads/shop-sqlite.sql) in your phone's browser, then:

```
termux-setup-storage
cp ~/storage/downloads/shop-sqlite.sql .
sqlite3 shop.db
.read shop-sqlite.sql
```

`termux-setup-storage` asks once for permission to use your phone's storage, and makes `~/storage/downloads` point at your Downloads folder. Then try [Your first 10 SQL queries](first-10-sql-queries.html).

## Where your database lives

`notes.db` is in Termux's home folder (`~`, which is `/data/data/com.termux/files/home`). Other apps can't see it there. To copy it out, for example to open it in a SQLite app or on your PC:

```
cp notes.db ~/storage/downloads/
```

Copy it when `sqlite3` isn't open on it, or use `.backup` as shown in [Backing up and restoring a database](backup-and-restore.html).

## Sources

- [SQLite: Command Line Shell](https://sqlite.org/cli.html) (dot-commands and `.mode box`)
- [Termux on F-Droid](https://f-droid.org/packages/com.termux/)
- [Termux app on GitHub](https://github.com/termux/termux-app) (install options and the note about the Google Play build)
