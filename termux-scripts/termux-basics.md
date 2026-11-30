---
title: "Termux basics for new users"
parent: Termux
nav_order: 1
---

# Termux Basics for New Users

Termux is a Linux terminal for Android. It needs no root, and it has its own package manager, so you can install tools like Git, Python, SQLite or an SSH server right on your phone. This page covers the first things to learn: installing packages, reaching your phone's files, and getting the keys a phone keyboard leaves out.

## Get the right build

Install Termux from [F-Droid](https://f-droid.org/en/packages/com.termux/) or from the [Termux GitHub releases](https://github.com/termux/termux-app/releases). Use one source for Termux and all its add-on apps (Termux:API, Termux:Boot and so on), because builds from different sources are signed with different keys and won't work together. To switch sources, uninstall Termux and every add-on first.

## Where things live

- Your home folder is `~`, which is `/data/data/com.termux/files/home`.
- Installed programs live under `$PREFIX`, which is `/data/data/com.termux/files/usr`. Config files that are in `/etc` on a normal Linux system are in `$PREFIX/etc` here.
- Other apps can't see inside these folders, and Termux can't see your photos or downloads until you allow it (see below).

## Installing packages with pkg

Termux uses `apt`, the same package system as Debian and Ubuntu, with a friendlier wrapper called `pkg`. Use `pkg`: it refreshes the package lists for you when needed and picks a mirror.

The first thing to do in a fresh install is bring everything up to date:

```
pkg upgrade
```

Do this again every week or so, and always before installing something new. Most "package not found" or broken-library errors in Termux come from mixing old and new packages.

The everyday commands:

| Command | What it does |
|:--|:--|
| `pkg install git` | Install a package (you can list several) |
| `pkg search sql` | Search package names and descriptions |
| `pkg show git` | Show a package's version, size and description |
| `pkg uninstall git` | Remove a package |
| `pkg list-installed` | List what you have installed |
| `pkg files git` | List the files a package installed |
| `pkg upgrade` | Update every installed package |
| `pkg help` | Show all commands, including the short forms |

There is no `sudo` in Termux, and you don't need it. Termux runs everything as its own app user, and `apt` refuses to run as root on purpose so it can't mess up file ownership.

### If downloads fail

If `pkg` can't reach its server, pick another mirror:

```
termux-change-repo
```

Choose a mirror close to you in the menu, then run `pkg upgrade` again.

## Reaching your phone's storage

Run this once:

```
termux-setup-storage
```

Android asks whether Termux may access your files. Say yes. Termux then makes a `~/storage` folder with shortcuts into your phone's shared storage:

| Folder | Points to |
|:--|:--|
| `~/storage/shared` | The top of your internal storage (what file managers call "Internal storage") |
| `~/storage/downloads` | Download |
| `~/storage/dcim` | DCIM (camera photos) |
| `~/storage/pictures` | Pictures |
| `~/storage/music` | Music |
| `~/storage/movies` | Movies |
| `~/storage/external-1` | Termux's own folder on an SD card, if you have one (`external` on older versions) |

For example, to copy a file you downloaded into your home folder:

```
cp ~/storage/downloads/notes.txt ~/
```

Be careful with `rm` in `~/storage`: files you delete there are gone from your phone, not just from Termux.

## The extra keys row

Phone keyboards have no Esc, Tab, Ctrl or arrow keys, so Termux adds a row of them above the keyboard. Tap **CTRL** and then a letter to send Ctrl plus that letter. If the row is missing, swipe in from the left edge of the screen and long-press **KEYBOARD**, or press **Volume Up + Q**.

### The volume keys as a keyboard

Termux also turns the volume keys into modifier keys:

- **Volume Down** acts as Ctrl. Volume Down + C stops a running command (Ctrl+C), and Volume Down + L clears the screen.
- **Volume Up** gives special keys: Volume Up + E is Esc, + T is Tab, + W A S D are the arrow keys, and + 1 to 0 are F1 to F10.

### Change the extra keys

The row is set in `~/.termux/termux.properties`. Create or open the file:

```
mkdir -p ~/.termux
nano ~/.termux/termux.properties
```

Add an `extra-keys` line. Each pair of square brackets inside is one row of keys:

```
extra-keys = [['ESC','/','-','HOME','UP','END','PGUP'], \
              ['TAB','CTRL','ALT','LEFT','DOWN','RIGHT','PGDN']]
```

You can use key names such as `ESC`, `TAB`, `CTRL`, `ALT`, `HOME`, `END`, `PGUP`, `PGDN`, `DEL`, `BKSP`, `ENTER` and the arrows `UP`, `DOWN`, `LEFT`, `RIGHT`, or any character, such as `'|'` or `'~'`. Save the file (in nano, Ctrl+O then Enter, then Ctrl+X to quit) and apply it:

```
termux-reload-settings
```

## Sessions, copy and paste

- **New window:** swipe in from the left edge and tap **NEW SESSION**. Each session is a separate shell, so you can run a server in one and work in another.
- **Copy:** long-press on text, drag the handles, then tap **Copy**.
- **Paste:** long-press an empty spot and tap **Paste**.
- **Exit:** type `exit` or press Ctrl+D in each session.

## Further reading

- [Customizing bash in Termux]({{ site.baseurl }}{% link termux-scripts/customize-bash.md %})
- [Reading and saving man pages]({{ site.baseurl }}{% link termux-scripts/man-pages.md %})
- [Run MariaDB and Adminer on your phone]({{ site.baseurl }}{% link databases/termux-mariadb-adminer-guide.md %})

## Sources

These pages were used to check the commands and key names above:

- Termux app README (where to install it, and not mixing sources): <https://github.com/termux/termux-app>
- Termux package management (community copy of the Termux wiki): <https://termux-wiki.vercel.app/package-management>
- Termux packages wiki, Package Management (mirror changes): <https://github.com/termux/termux-packages/wiki/Package-Management>
- Termux storage page (copy of the old termux.github.io docs): <https://github.com/Auxilus/termux.github.io/blob/master/storage.md>
- Mobile Coding Hub, Termux extra keys: <https://mobile-coding-hub.github.io/termux/customisation/extra_keys>
- Ivon's blog, Termux file management: <https://ivonblog.com/en-us/posts/termux-file-management/>
