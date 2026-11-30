---
title: "Customizing bash in Termux"
parent: Termux
nav_order: 2
---

# Customizing Bash in Termux

Typing the same long commands on a phone keyboard gets old fast. Bash lets you give them short names with aliases and functions, and keep them in a file that loads every time you open Termux. This page shows how, and how to fix the file when it stops loading.

## The file: ~/.bashrc

Bash reads `~/.bashrc` when a new session starts. Termux doesn't create it for you, so make it:

```
nano ~/.bashrc
```

Anything you put here runs at the start of every new session. After saving, load it into the session you're in with:

```
source ~/.bashrc
```

(`. ~/.bashrc` does the same thing.)

## Aliases: short names for commands

An alias swaps one word for a longer command:

```
alias ll='ls -lah'
alias up='pkg upgrade'
alias ..='cd ..'
alias dl='cd ~/storage/downloads'
alias myip='ip addr show wlan0'
```

Rules worth knowing:

- No spaces around the `=`.
- Put the command in single quotes.
- Type `alias` on its own to list every alias, and `unalias ll` to remove one from the current session.

Aliases only swap text at the start of a command. They can't take arguments in the middle, and they can't contain `if` or loops. For that you want a function.

## Functions: commands with arguments

A function is a small named script. `$1` is the first argument, `$2` the second, and `"$@"` is all of them:

```
# Make a folder and go into it
mkcd() {
  mkdir -p "$1" && cd "$1"
}

# Show the last N commands from history (20 if you give no number)
hh() {
  history | tail -n "${1:-20}"
}

# Back up a file with today's date in its name
bak() {
  cp "$1" "$1.$(date +%Y-%m-%d).bak"
}
```

Use them like any command: `mkcd projects/sql`, `hh 50`, `bak ~/.bashrc`.

## A nicer prompt

The `PS1` variable sets what your prompt looks like. This one shows the current folder in blue and a `$`:

```
PS1='\[\e[34m\]\w\[\e[0m\] \$ '
```

`\w` is the current folder, and the `\[\e[34m\]` and `\[\e[0m\]` parts turn the color on and off. Keep the `\[` and `\]` around color codes, or long commands will wrap strangely.

## Other useful lines

```
# Keep more history, and skip duplicates
HISTSIZE=5000
HISTCONTROL=ignoredups

# Use nano for anything that opens an editor (git commit, crontab, ...)
export EDITOR=nano

# Run your own scripts from ~/bin by name
export PATH="$HOME/bin:$PATH"
```

## When your .bashrc won't load

### Check for errors

If a new session prints an error, or your aliases are missing, run:

```
bash -n ~/.bashrc
```

`-n` reads the file and reports syntax errors without running anything. No output means the syntax is fine. Then run `source ~/.bashrc` to see any errors that happen while it runs, with line numbers.

### A real example: an alias and a function with the same name

Say your `.bashrc` has these two lines:

```
alias h='history | tail -20'
h() { history | tail -n "${1:-20}"; }
```

Loading it fails with:

```
bash: syntax error near unexpected token `('
```

The line with `h()` looks fine, so why? Bash expands aliases as it reads each line, before it understands what the line means. By the time it reaches `h()`, `h` is already an alias, so bash actually sees:

```
history | tail -20() { history | tail -n "${1:-20}"; }
```

and that is not valid bash.

Fixes, best first:

1. **Rename one of them.** Calling the function `hh` ends the clash, and it's the clearest fix.
2. **Remove the alias first.** Delete the `alias h=...` line, or put `unalias h 2>/dev/null` just above the function.

Writing the function as `function h { ... }` also stops the error, but the alias still wins whenever you type `h`, so the function never runs. Don't rely on that one.

To see what a name currently means, use `type`:

```
type h
```

It tells you whether `h` is an alias, a function, a built-in or a program.

### Changes don't show up

- The file only loads in new sessions. Run `source ~/.bashrc`, or open a new session from the left drawer.
- Check the file name: it's `~/.bashrc`, with the dot, in your home folder.
- If you also have a `~/.bash_profile`, some setups read that file instead of `.bashrc`. Add this line to `~/.bash_profile` so it loads `.bashrc` too:

  ```
  [ -f ~/.bashrc ] && . ~/.bashrc
  ```

### Locked out by a broken file

If a mistake in `.bashrc` makes every new session close or hang, start bash without it from a session that still works:

```
bash --norc
```

Then fix the file with `nano ~/.bashrc`.

If no session works at all, close every Termux session and open a failsafe session: long-press the Termux app icon and tap **Failsafe**, or long-press **NEW SESSION** in the left drawer. This opens Android's own basic shell instead of bash, so your `.bashrc` doesn't run. It is very limited, but it can rename the broken file out of the way:

```
mv ~/.bashrc ~/.bashrc.broken
```

Open a normal session, and fix the file from there with `nano ~/.bashrc.broken` before renaming it back.

## Further reading

- [Termux basics for new users]({{ site.baseurl }}{% link termux-scripts/termux-basics.md %})
- [Reading and saving man pages]({{ site.baseurl }}{% link termux-scripts/man-pages.md %}), which includes a handy function for your `.bashrc`

## Sources

- GNU Bash manual, Bash Startup Files: <https://www.gnu.org/s/bash/manual/html_node/Bash-Startup-Files.html>
- GNU Bash manual, Aliases: <https://www.gnu.org/software/bash/manual/html_node/Aliases.html>
- GNU Bash manual, Controlling the Prompt: <https://www.gnu.org/software/bash/manual/html_node/Controlling-the-Prompt.html>
- Termux, recovering a broken environment (community copy of the Termux wiki): <https://termux-wiki.vercel.app/recover-a-broken-environment>

The alias clash example above was reproduced and tested in bash.
