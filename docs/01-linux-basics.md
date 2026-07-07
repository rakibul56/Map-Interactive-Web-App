# Module 1 — Linux & Shell Basics for Operators

Goal: be comfortable operating the Linux machine this app will run on.
Everything here works on Ubuntu/Debian; use a VM, WSL2, or any cloud VPS.

## 1. The survival toolkit

Learn these by *using* them on your machine while the app runs:

| Task | Commands |
|---|---|
| Where am I / what's here | `pwd`, `ls -la`, `cd`, `tree` |
| Read files | `cat`, `less`, `head`, `tail -f` |
| Find things | `find / -name "*.log"`, `grep -r "PORT" .` |
| Processes | `ps aux`, `top`/`htop`, `kill`, `pkill -f node` |
| Disk & memory | `df -h`, `du -sh *`, `free -h` |
| Network | `ss -tulpn`, `curl -v`, `ping`, `ip a` |
| Permissions | `chmod`, `chown`, `ls -l` (learn to read `rwxr-xr--`) |
| Text plumbing | pipes `\|`, redirection `>` `>>` `2>&1`, `wc -l`, `sort`, `uniq -c`, `awk '{print $1}'` |

**Exercise 1.1** — Open `scripts/server-report.sh`. Run it. For every command
in it, read `man <command>` (or `<command> --help`) until the output makes
sense. Add a new section that shows the 5 largest files under `/var/log`.

## 2. Users, sudo, and permissions

Concepts: root vs normal users, `sudo`, groups, file modes (owner/group/other).

**Exercise 2.1** — Read the "Creating non-root user" block in
`scripts/setup-ubuntu-server.sh`. Why do we copy `authorized_keys` and then
`chmod 700 ~/.ssh`? What breaks if the permissions are `777`?

**Exercise 2.2** — Explain why `Server/Dockerfile` contains `USER node`.
What could an attacker do differently if the app ran as root in the container?

## 3. Services with systemd

systemd starts, supervises and restarts the programs a server runs.

```bash
systemctl status docker        # is it running? enabled at boot?
systemctl list-units --type=service --state=running
journalctl -u docker -f        # follow a service's logs
```

**Exercise 3.1** — Read `deploy/systemd/eduinfo.service` including its
comments. What does `WantedBy=multi-user.target` do? Why `RemainAfterExit=yes`?

**Exercise 3.2** — Read `deploy/systemd/eduinfo-backup.timer`. Write the
equivalent crontab line, then explain the one capability the timer has that
cron doesn't (hint: `Persistent=`).

## 4. Scheduled jobs: cron

```bash
crontab -e          # edit your user's crontab
crontab -l          # list it
```

Cron line anatomy: `minute hour day-of-month month day-of-week command`.

**Exercise 4.1** — Schedule `scripts/healthcheck.sh` to run every 5 minutes,
appending output to `/var/log/eduinfo-health.log`. Then read
`deploy/logrotate/eduinfo` and explain how that log file is prevented from
growing forever.

## 5. SSH & remote work

- Generate a key: `ssh-keygen -t ed25519`
- Copy it to a server: `ssh-copy-id user@host`
- `scp`/`rsync` to move files.

**Exercise 5.1** — In `scripts/setup-ubuntu-server.sh`, find the SSH
hardening drop-in. What attack does `PasswordAuthentication no` stop?
Why is `MaxAuthTries 3` alone not enough (hint: fail2ban)?

## 6. Bash scripting

Read `scripts/backup-mongo.sh` — it demonstrates the essentials:
`set -euo pipefail`, variables with defaults (`${VAR:-default}`), command
substitution, loops, exit codes.

**Exercise 6.1** — Write `scripts/disk-alert.sh`: exit 1 and print a warning
if root filesystem usage exceeds 80%. (Hint: `df --output=pcent / | tail -1`.)

## Rebuild challenge

Delete `scripts/server-report.sh` and rewrite it from scratch without
looking. Compare with `git diff`, restore with `git checkout -- .`.
