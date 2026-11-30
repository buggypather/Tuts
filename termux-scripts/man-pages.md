---
title: "Reading and saving man pages"
parent: Termux
nav_order: 3
---

# Reading and Saving Man Pages in Termux

Almost every command-line tool comes with a manual page, a "man page", that lists its options and shows how to use it. This page shows how to install them in Termux, move around in them, and save one as Markdown or plain text so you can read it later or keep it in your notes.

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

## Further reading

- [Termux basics for new users]({{ site.baseurl }}{% link termux-scripts/termux-basics.md %})
- [Customizing bash in Termux]({{ site.baseurl }}{% link termux-scripts/customize-bash.md %})

## Sources

- Termux package management page, which notes that man pages need the `man` package (copy of the old termux.github.io docs): <https://github.com/shai-dinosaur-guy/termux.github.io/blob/master/package-management.md>
- Pandoc in Termux, from the pandoc wiki: <https://github.com/jgm/pandoc/wiki/Pandoc-in-Termux>

The `manmd` function and the plain-text command were tested on a compressed and an uncompressed man page.
