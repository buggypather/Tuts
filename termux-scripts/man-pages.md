---
title: "Reading and saving man pages"
parent: Termux
nav_order: 3
---

# Reading and Saving Man Pages in Termux

Almost every command-line tool comes with a manual page, a "man page", that lists its options and shows how to use it. This page shows how to install them in Termux, move around in them, and save one, or all of them, as Markdown or plain text so you can read them later or keep them in your notes.

## Install the manual

Termux doesn't include the man reader by default:

```
pkg install man
```

Now open the page for any command you have installed:

```
man mkdir
```

## Moving around in a man page

A man page opens in a pager, a program that shows long text one screen at a time. The keys:

| Key | What it does |
|:--|:--|
| **Space** | Down one screen |
| **b** | Back up one screen |
| **Enter** or **j** | Down one line |
| **k** | Up one line |
| **g** | Go to the top |
| **G** | Go to the end |
| **/word** then **Enter** | Search forward for "word" |
| **n** | Next match |
| **N** | Previous match |
| **h** | Help with all the keys |
| **q** | Quit |

On a phone, you can also scroll with your finger, and the extra keys row gives you the arrow keys and **PGUP**/**PGDN**.

### How a man page is laid out

Most pages use the same headings, so you learn to jump to the part you need:

- **NAME:** the command and a one-line summary.
- **SYNOPSIS:** how to type it. Things in `[brackets]` are optional, and `...` means "you can give more than one".
- **DESCRIPTION:** what it does, and usually the list of options.
- **EXAMPLES:** worth searching for with `/EXAMPLES`, when a page has them.
- **SEE ALSO:** related commands.

### Sections

Some names have more than one page, in different numbered sections. Section 1 is commands, section 5 is file formats, and section 8 is admin commands. Ask for a section by putting its number first:

```
man 5 sshd_config
```

### No man page?

Not every Termux package ships one. Try the command's own help instead:

```
git --help
pkg help
```

## Save a man page as Markdown

Reading on a small screen is easier in a notes app or Markdown viewer. Pandoc can turn a man page into Markdown. Install it:

```
pkg install pandoc
```

If `pkg` can't find pandoc on your device, the pandoc wiki explains how to use pandoc's own ARM build in Termux instead (see Sources below).

Then add this function to your `~/.bashrc` (see [Customizing bash in Termux]({{ site.baseurl }}{% link termux-scripts/customize-bash.md %})):

```
manmd() {
  mkdir -p ~/man-notes
  zcat -f "$(man -w "$1")" | pandoc -f man -t gfm -o ~/man-notes/"$1".md
  man "$1"
}
```

Load it with `source ~/.bashrc`, then run:

```
manmd mkdir
```

It saves `~/man-notes/mkdir.md` and then opens the page as usual.

How it works, step by step:

1. `mkdir -p ~/man-notes` makes the notes folder if it isn't there yet.
2. `man -w mkdir` doesn't show the page. It prints where the page's source file is.
3. Man page files are often compressed (they end in `.gz`). `zcat -f` unpacks a compressed file, and passes an uncompressed one through unchanged, so it works for both.
4. `pandoc -f man -t gfm` reads the man page format and writes GitHub-flavored Markdown into the file after `-o`.
5. `man "$1"` opens the page so you can read it now too.

To read your saved pages on your phone outside Termux, copy them to shared storage (after running `termux-setup-storage` once):

```
cp ~/man-notes/*.md ~/storage/shared/Documents/
```

## Save a man page as plain text

No pandoc? You can save the page as it appears on screen:

```
man mkdir | sed 's/.\x08//g' > mkdir.txt
```

When a man page is sent into a pipe instead of the screen, bold and underlined words come out as "letter, backspace, letter" pairs, which show up as junk in a text editor. The `sed` part deletes each character that is followed by a backspace (`\x08`), which leaves clean text.

## Save the docs for everything installed at once

`manmd` saves one page at a time. These two functions save every man page and every `--help` screen on your device in one run. Termux installs every package into the same folder, `$PREFIX`, so "everything" means every package you've installed (gh, nodejs, mysql and so on), not just the commands Termux came with.

You need `man` and `pandoc` installed, as above.

### Add the functions to your bashrc

Open `~/.bashrc` (for example with `nano ~/.bashrc`) and add both functions at the end:

```
# Save every installed package's man pages as Markdown.
manmd_pkgs() {
  out=~/man-notes
  mkdir -p "$out"
  : > "$out/no-man-page.txt"
  for pkg in $(dpkg-query -W -f='${Package}\n'); do
    pages=$(dpkg -L "$pkg" 2>/dev/null | grep "/share/man/man[0-9]/.")
    if [ -z "$pages" ]; then
      echo "$pkg" >> "$out/no-man-page.txt"
      continue
    fi
    mkdir -p "$out/$pkg"
    for f in $pages; do
      [ -f "$f" ] || continue
      name=$(basename "$f"); name=${name%.gz}
      zcat -f "$f" | pandoc -f man -t gfm -o "$out/$pkg/$name.md" 2>/dev/null \
        || echo "skipped $pkg/$name"
    done
  done
  echo "Done. Packages with no man page are listed in $out/no-man-page.txt"
}

# Save every installed command's help screen (--help, --h, -help or -h).
helpnotes() {
  out=~/man-notes/help
  mkdir -p "$out"
  skip=" termux-reset login su reboot shutdown "
  for pkg in $(dpkg-query -W -f='${Package}\n'); do
    for cmd in $(dpkg -L "$pkg" 2>/dev/null | grep "^$PREFIX/bin/."); do
      [ -f "$cmd" ] && [ -x "$cmd" ] || continue
      name=$(basename "$cmd")
      case "$skip" in *" $name "*) continue ;; esac
      for flag in --help --h -help -h; do
        text=$(timeout 5 "$cmd" "$flag" </dev/null 2>&1)
        status=$?
        if [ $status -ne 124 ] && [ -n "$text" ]; then
          mkdir -p "$out/$pkg"
          printf '# %s %s\n\n```\n%s\n```\n' "$name" "$flag" "$text" > "$out/$pkg/$name.md"
          break
        fi
      done
    done
  done
  echo "Done. Help pages are in $out"
}
```

Save the file, then load it:

```
source ~/.bashrc
```

### Run them

```
manmd_pkgs
helpnotes
```

Each can take a few minutes if you have a lot installed.

### What you get

- `~/man-notes/<package>/` holds that package's man pages, one Markdown file each, like `~/man-notes/coreutils/mkdir.1.md`. Some packages, like gh and npm, have a page for every subcommand, so expect a lot of files.
- `~/man-notes/no-man-page.txt` lists the packages that came with no man page.
- `~/man-notes/help/<package>/<command>.md` holds each command's help screen. The title line shows which flag worked.

### How they work

1. `dpkg-query -W -f='${Package}\n'` lists every installed package, one name per line.
2. `dpkg -L <package>` lists every file that package installed. `grep` keeps just the man pages (for `manmd_pkgs`) or the programs in `$PREFIX/bin` (for `helpnotes`).
3. `manmd_pkgs` converts each page the same way `manmd` does, with `zcat -f` and `pandoc`, but doesn't open it.
4. `helpnotes` runs each program with `--help`, then `--h`, `-help` and `-h`, and keeps the first one that prints something.

### Things to know

- `helpnotes` really runs each program. `timeout 5` stops any that run longer than 5 seconds, and `</dev/null` gives them no keyboard input, so a program that waits for you can't stall the loop. It skips a few commands, like `termux-reset`, that you'd never want run by accident. Add names to the `skip` line to skip more.
- Some programs treat `-h` as something else. For `ls` it means human-readable sizes, so a few files hold normal output instead of help.
- A few man pages just point to another page, so their Markdown files come out nearly empty.

## Further reading

- [Termux basics for new users]({{ site.baseurl }}{% link termux-scripts/termux-basics.md %})
- [Customizing bash in Termux]({{ site.baseurl }}{% link termux-scripts/customize-bash.md %})

## Sources

- Termux package management page, which notes that man pages need the `man` package (copy of the old termux.github.io docs): <https://github.com/shai-dinosaur-guy/termux.github.io/blob/master/package-management.md>
- Pandoc in Termux, from the pandoc wiki: <https://github.com/jgm/pandoc/wiki/Pandoc-in-Termux>

The `manmd` function and the plain-text command were tested on a compressed and an uncompressed man page. The `manmd_pkgs` and `helpnotes` functions were checked for bash syntax.
