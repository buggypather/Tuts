---
title: "Git and GitHub from Termux"
parent: Termux
nav_order: 5
---

# Git and GitHub From Termux

Git keeps a history of every change to your files, and GitHub stores a copy online so you can share it or pick it up on another device. Both work fine from Termux. This page covers setting Git up, the everyday clone, commit and push loop, and the two ways to log in to GitHub: a token or an SSH key.

## Install and introduce yourself

```
pkg upgrade
pkg install git openssh
```

(`openssh` is only needed if you use an SSH key, but it's handy to have.)

Tell Git the name and email to put on your commits:

```
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
```

Use the email on your GitHub account so GitHub links the commits to you. If you'd rather keep your email private, GitHub's email settings page gives you a private "noreply" address you can use here instead.

Optional, but nice on a phone:

```
git config --global core.editor nano
git config --global init.defaultBranch main
```

## Where to keep your projects

Keep your repositories in your Termux home folder, for example `~/projects`:

```
mkdir -p ~/projects
cd ~/projects
```

Repositories in shared storage (`~/storage/shared/...`) are slower, lose file permissions such as "this script is runnable", and Git refuses to work in them at first with this error:

```
fatal: detected dubious ownership in repository at '/storage/emulated/0/...'
```

That happens because Android, not Termux, owns the files there. If you really need a repository in shared storage, for example to open its files in another app, tell Git that this one folder is safe, using the path from the error message:

```
git config --global --add safe.directory /storage/emulated/0/Documents/my-notes
```

Some guides tell you to use `'*'` instead of a path. That turns the check off for every folder, so prefer the single path.

## The everyday loop

Copy a repository from GitHub to your phone:

```
git clone https://github.com/USERNAME/REPO.git
cd REPO
```

Make your changes, then:

```
git status                       # what changed?
git add notes.md                 # pick files for the next commit (git add . for all)
git commit -m "Add notes on joins"
git push                         # send your commits to GitHub
```

And to get changes you made somewhere else (on GitHub's website or your PC):

```
git pull
```

Get in the habit of running `git pull` before you start working, so your phone has the latest version.

### Put an existing folder on GitHub

First create an empty repository on GitHub (no README), then in your folder:

```
git init
git add .
git commit -m "First version"
git branch -M main
git remote add origin https://github.com/USERNAME/REPO.git
git push -u origin main
```

The `-u` makes later pushes just `git push`.

## Logging in to GitHub

GitHub doesn't accept your account password when Git asks for one. You have two choices.

### Option A: a personal access token (HTTPS)

A token is a long random password that only works for what you allow.

1. On GitHub, open **Settings**, then **Developer settings**, then **Personal access tokens**. GitHub recommends **Fine-grained tokens**.
2. Create a token. Give it an expiration date, pick the repositories it may use, and under repository permissions set **Contents** to **Read and write** (needed to push).
3. Copy the token now. GitHub shows it only once.

The next time `git push` asks for a username and password, enter your GitHub username, and paste the token as the password.

To stop Git asking every time, it can remember the token:

```
git config --global credential.helper store
```

This saves the token in plain text in `~/.git-credentials`. Other apps can't read your Termux home folder, but anyone who gets into your Termux can, so treat the token like a password. If you'd rather not store it, this keeps it in memory for an hour instead:

```
git config --global credential.helper 'cache --timeout=3600'
```

### Option B: an SSH key

With a key, you never type a password or token. Make a key in Termux:

```
ssh-keygen -t ed25519 -C "you@example.com"
```

Press Enter to save it in the default place. A passphrase is optional but adds protection if someone gets your phone.

Show the public key and copy it (long-press to select it, then **Copy**):

```
cat ~/.ssh/id_ed25519.pub
```

On GitHub, open **Settings**, then **SSH and GPG keys**, then **New SSH key**. Give it a title such as "Phone (Termux)", leave the key type as **Authentication**, paste the key, and save.

Test it:

```
ssh -T git@github.com
```

Answer `yes` to the first-time question. Success looks like this, with your username:

```
Hi USERNAME! You've successfully authenticated, but GitHub does not provide shell access.
```

Now clone with the SSH address instead of the `https://` one:

```
git clone git@github.com:USERNAME/REPO.git
```

To switch a repository you already cloned over HTTPS:

```
git remote set-url origin git@github.com:USERNAME/REPO.git
```

## Troubleshooting

- **Push asks for a password and then fails:** you typed your GitHub password. Use a token (Option A) or switch to SSH (Option B).
- **"Permission denied (publickey)":** GitHub doesn't have your key. Check it's added on GitHub, and that `ssh -T git@github.com` works.
- **Push "rejected" because the remote has work you don't have:** run `git pull`, then `git push` again.
- **"dubious ownership":** the repository is in shared storage. See [Where to keep your projects](#where-to-keep-your-projects).

## Further reading

- [SSH into your phone from your PC]({{ site.baseurl }}{% link termux-scripts/ssh-into-your-phone.md %}), which uses SSH keys the other way round
- [Termux basics for new users]({{ site.baseurl }}{% link termux-scripts/termux-basics.md %})

## Sources

- GitHub Docs, Managing your personal access tokens: <https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/managing-your-personal-access-tokens>
- GitHub Docs, Generating a new SSH key: <https://docs.github.com/en/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent>
- GitHub Docs, Adding a new SSH key to your GitHub account: <https://docs.github.com/en/authentication/connecting-to-github-with-ssh/adding-a-new-ssh-key-to-your-github-account>
- GitHub Docs, Testing your SSH connection: <https://docs.github.com/en/authentication/connecting-to-github-with-ssh/testing-your-ssh-connection>
- Gist on Git's "dubious ownership" error in Termux shared storage: <https://gist.github.com/volkbay/e0d4d8b277fea95e37734336d970c4ac>
- Git documentation, safe.directory: <https://code.googlesource.com/git/+/HEAD/Documentation/config/safe.adoc>
