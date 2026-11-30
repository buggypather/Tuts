---
title: "SSH into your phone from your PC"
parent: Termux
nav_order: 4
---

# SSH Into Your Phone From Your PC

Typing long commands on a phone is slow. With an SSH server running in Termux, you can open a terminal on your Windows PC (or any computer), log in to your phone over Wi-Fi, and use a real keyboard and a big screen. This page sets it up, then switches you from a password to a key, which is safer and saves typing.

## What you need

- Termux on your phone ([Termux basics]({{ site.baseurl }}{% link termux-scripts/termux-basics.md %}) if you're new).
- A PC on the same Wi-Fi network as the phone.
- An SSH client on the PC. Windows 10 and 11 can use OpenSSH's `ssh` command, and most recent installs already have it: open PowerShell and type `ssh`. If Windows says it doesn't know the command, add **OpenSSH Client** under **Optional features** in Settings.

## Step 1: Start the server on the phone

In Termux:

```
pkg upgrade
pkg install openssh
passwd
sshd
```

- `passwd` sets the password you'll log in with. It doesn't show what you type, so type carefully. You only need to do this once.
- `sshd` starts the server. It runs in the background, so you get your prompt back straight away.

Termux's SSH server listens on port **8022**, not the usual 22, because Android apps aren't allowed to use ports below 1024.

## Step 2: Find your username and the phone's address

Still on the phone:

```
whoami
ip addr show wlan0
```

`whoami` prints your Termux username. It looks like `u0_a123`, with your own numbers. In the `ip` output, find the line starting with `inet`: the address before the `/` is your phone's address on the Wi-Fi, for example `192.168.1.50`.

If the `ip` command prints nothing useful, look in your phone's Wi-Fi settings: tap the network you're connected to and look for **IP address**.

## Step 3: Log in from the PC

In PowerShell on the PC, using your own username and address:

```
ssh -p 8022 u0_a123@192.168.1.50
```

The first time, ssh asks whether you trust this new host. Type `yes`. Then enter the password you set with `passwd`. You're now in Termux, from your PC. Type `exit` to leave.

## Step 4: Switch to a key instead of a password

A key pair is two files: a private key that stays on your PC, and a public key you give to the phone. Once the phone has the public key, you log in without a password.

On the PC, in PowerShell, make a key pair:

```
ssh-keygen -t ed25519
```

Press Enter to accept the default place (your user folder's `.ssh` folder). You can set a passphrase to protect the key, or press Enter twice for none.

Copy the public key to the phone. This one command logs in with your password one last time and adds the key to the phone's list of allowed keys:

```
type $env:USERPROFILE\.ssh\id_ed25519.pub | ssh -p 8022 u0_a123@192.168.1.50 "mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 700 ~/.ssh && chmod 600 ~/.ssh/authorized_keys"
```

(On Linux or macOS, `ssh-copy-id -p 8022 u0_a123@192.168.1.50` does the same thing.)

Now log in again:

```
ssh -p 8022 u0_a123@192.168.1.50
```

It should go straight in, or ask only for the key's passphrase if you set one.

### Optional: turn off password logins

Once key login works, you can stop the server from accepting passwords at all. On the phone, open the server's settings:

```
nano $PREFIX/etc/ssh/sshd_config
```

Find the `PasswordAuthentication` line (add it if it's missing) and make it:

```
PasswordAuthentication no
```

Save, then restart the server:

```
pkill sshd
sshd
```

Test from the PC **before** you close your phone session, so you can undo the change if something is wrong.

## Step 5: A shortcut name on the PC

Instead of typing the port, user and address every time, give the phone a name. On the PC, create or open the file `.ssh\config` in your user folder (for example with `notepad $env:USERPROFILE\.ssh\config`) and add:

```
Host phone
    HostName 192.168.1.50
    Port 8022
    User u0_a123
```

Now `ssh phone` is all you need.

## Copying files between PC and phone

`scp` uses the same login. Note that `scp` uses a capital `-P` for the port:

```
scp -P 8022 notes.txt u0_a123@192.168.1.50:~/
scp -P 8022 u0_a123@192.168.1.50:~/backup.sql .
```

With the shortcut from Step 5, this is just `scp notes.txt phone:~/`.

## Everyday use and troubleshooting

- **Stop the server:** `pkill sshd`. It also stops when Android closes Termux, and it doesn't start by itself after a reboot. Run `sshd` again when you need it, or start it at boot with the Termux:Boot app.
- **Connection drops when the screen is off:** Android may pause Termux to save battery. Run `termux-wake-lock` on the phone to keep it awake while you work (and `termux-wake-unlock` when you're done).
- **"Connection refused":** the server isn't running, or you forgot `-p 8022`.
- **"Connection timed out":** the PC and phone aren't on the same network, or the phone's address changed. Check it again with `ip addr show wlan0`.
- **Server problems:** `sshd` writes its messages to Android's system log. See them with `logcat -s 'sshd:*'`.

## Further reading

- [Git and GitHub from Termux]({{ site.baseurl }}{% link termux-scripts/git-and-github.md %}), which uses the same kind of SSH key
- [Run MariaDB and Adminer on your phone]({{ site.baseurl }}{% link databases/termux-mariadb-adminer-guide.md %})

## Sources

- Termux wiki, Remote Access (community mirror of wiki.termux.com): <https://letscooking.netlify.app/host-https-wiki.termux.com/wiki/Remote_Access>
- dmotte's notes on Termux sshd: <https://dmotte.github.io/misc/knowledge/termux-sshd>
- "Connecting to your Android device via SSH from Linux: a complete Termux guide" on DEV Community: <https://dev.to/chami/connecting-to-your-android-device-via-ssh-from-linux-a-complete-termux-guide-4lhd>
- Microsoft Learn, Key-based authentication in OpenSSH for Windows: <https://learn.microsoft.com/en-us/windows-server/administration/openssh/openssh_keymanagement>
- Microsoft Learn, OpenSSH for Windows overview: <https://learn.microsoft.com/en-us/windows-server/administration/openssh/openssh-overview>
