---
title: "MariaDB + Adminer on Android with Termux"
parent: Databases
nav_order: 3
---

# MariaDB + Adminer on Android with Termux

A beginner's guide to running a MariaDB database on an Android phone and managing it from Chrome with Adminer (a lightweight, phpMyAdmin-style web page). Every error below is one we actually hit, with the fix that worked.

## What you need

- [Termux](https://termux.dev) installed (the F-Droid or GitHub build, not the old Play Store one)
- Chrome or any browser on the phone

## 1. Install MariaDB and PHP

```
pkg update
pkg install mariadb php
```

## 2. Start MariaDB

```
mariadbd-safe &
```

Wait a few seconds before connecting.

## 3. Find your Termux user name

Termux runs as a user like `u0_a270`. The number differs per phone, so check yours:

```
whoami
```

In the steps below, replace `u0_a270` with what `whoami` printed.

## 4. Log in from the terminal

```
mariadb
```

If you get a MariaDB prompt (`MariaDB [(none)]>`), skip to step 6.
If you get "Access denied", go to step 5.

## 5. Fix "Access denied" (rebuild the logins)

The `root` account only lets in a system user literally named `root`, and Termux never runs as root, so `mariadb -u root` fails with `ERROR 1698`. The fix is to start MariaDB once with password checks off and create a login for your own Termux user.

**5a. Stop every running copy of MariaDB.** Stop the helper script first, or it restarts the server:

```
pkill -9 -f mariadbd-safe
pkill -9 mariadbd
sleep 3
pgrep -af mariadbd
```

Repeat until `pgrep` prints nothing.

**5b. Start it with checks off, in the foreground:**

```
rm -f $PREFIX/var/run/mysqld.sock
mariadbd --skip-grant-tables
```

It may print a few lines and then just sit there. That means it is running. Leave this session open.

**5c. Open a second Termux session** (swipe in from the left edge, tap New session) and connect:

```
mariadb
```

**5d. At the MariaDB prompt, create the logins** (use your own `whoami` name and pick your own user name and password):

```
FLUSH PRIVILEGES;
CREATE OR REPLACE USER 'u0_a270'@'localhost' IDENTIFIED VIA unix_socket;
GRANT ALL PRIVILEGES ON *.* TO 'u0_a270'@'localhost' WITH GRANT OPTION;
CREATE OR REPLACE USER 'myuser'@'127.0.0.1' IDENTIFIED BY 'yourpassword';
GRANT ALL PRIVILEGES ON *.* TO 'myuser'@'127.0.0.1';
EXIT;
```

- The first login lets you type plain `mariadb` in Termux with no password.
- The second is a password login for Adminer.

**5e. Restart normally so password checks are back on:**

```
mariadb-admin shutdown
mariadbd-safe &
```

Don't skip this. While `--skip-grant-tables` is on, anyone can log in with no password.

## 6. Install Adminer

Adminer is a single PHP file:

```
mkdir -p ~/adminer && cd ~/adminer
curl -L -o index.php https://www.adminer.org/latest.php
```

## 7. Start Adminer

```
cd ~/adminer && php -S 127.0.0.1:8090
```

Leave this session open while you use Adminer. Press Ctrl+C to stop it.

Port 8090 is just a choice. If another app already uses that port, Chrome shows that app instead of Adminer, so pick another number such as 8091.

## 8. Log in from Chrome

Open `http://127.0.0.1:8090` and fill in:

| Field | Value |
|---|---|
| System | MySQL |
| Server | 127.0.0.1 |
| Username | the user from step 5d (e.g. `myuser`) |
| Password | its password |
| Database | leave blank |

## Troubleshooting

| Error | What it means | Fix |
|---|---|---|
| `ERROR 1290 ... running with the --skip-grant-tables option` | Password checks are off, so user commands are blocked | Run `FLUSH PRIVILEGES;` first, then restart normally (step 5e) |
| `ERROR 1698 Access denied for user 'root'@'localhost'` | root only accepts the system user `root` | Create a login for your Termux user (step 5) |
| `ERROR 1045 Access denied for user 'u0_a...'` | Your Termux user has no MariaDB login, or an old server is still running with checks on | Stop every copy (5a), then do 5b to 5e |
| `mariadb-admin: ... Access denied` on shutdown | Same as above, so you can't shut down politely | Use `pkill` (step 5a) |
| `ERROR 2002 Can't connect ... through socket ... (111)` | No server is listening on the socket | Start MariaDB (step 2 or 5b) |
| `Could not get an exclusive lock` / `Unable to lock ./ibdata1` | Another MariaDB is still running and holding its files | Stop every copy (5a) until `pgrep` shows nothing |
| Chrome shows some other app at `127.0.0.1:8080` | Another app already uses that port | Serve Adminer on a different port (step 7) |
| Adminer login says "connection refused" | MariaDB isn't listening on TCP port 3306 | Check with `nc -zv 127.0.0.1 3306`, and make sure MariaDB is running |

### Things to avoid

- Don't delete `mysqld.sock` while MariaDB is running. The server keeps running but nothing can reach it.
- Don't `pkill mariadbd` without stopping `mariadbd-safe` first, or it starts the server again right away.

## Handy commands

Newer Android blocks `ss` and `netstat` from listing ports (you'll see "no support for AF INET"), so check ports by trying to connect instead:


```
pgrep -af mariadbd          # is MariaDB running?
nmap -p- 127.0.0.1          # which ports are open (pkg install nmap)
nc -zv 127.0.0.1 3306       # is one port open? (pkg install netcat-openbsd)
mariadb -e "SHOW VARIABLES LIKE 'port'"   # MariaDB's port
mariadb-admin shutdown      # stop MariaDB cleanly
mariadbd-safe &             # start MariaDB
```
