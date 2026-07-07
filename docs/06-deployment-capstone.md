# Module 6 — Capstone: Deploy to a Real Server

Everything comes together: you take a fresh Linux VPS and turn it into a
hardened host running this app, reachable from the internet, surviving
reboots, backed up nightly.

Budget option: any €3–5/month VPS (Hetzner, DigitalOcean, OVH…) or a free
local VM (VirtualBox/UTM with Ubuntu Server) — the steps are identical,
you'll just skip the public domain parts on a local VM.

## Step 1 — Provision & harden

1. Create an Ubuntu 24.04 server; add your SSH public key during creation.
2. Log in as root and fetch the repo:
   ```bash
   ssh root@<ip>
   git clone https://github.com/rakibul56/Map-Interactive-Web-App /opt/eduinfo
   cd /opt/eduinfo
   bash scripts/setup-ubuntu-server.sh
   ```
3. **Before closing the root session**, open a second terminal and confirm
   `ssh deploy@<ip>` works (the script disabled password logins — if your
   key isn't set up you'd lock yourself out).
4. Verify hardening: `ufw status`, `fail2ban-client status sshd`,
   `sudo sshd -T | grep -E 'permitrootlogin|passwordauthentication'`.

## Step 2 — First deployment

```bash
ssh deploy@<ip>
cd /opt/eduinfo
cp .env.example .env       # defaults are fine for compose
docker compose up -d --build
docker compose ps          # wait for healthy
curl localhost:8080/health
curl "localhost:8080/api/test/v1"    # seed the map data once
```

UFW currently allows 80/443 but the app listens on 8080. Two options —
pick one and understand the tradeoff:
- quick: `sudo ufw allow 8080/tcp` and browse `http://<ip>:8080`;
- proper: set `CLIENT_PORT=80` in `.env` (ports <1024 need the docker
  daemon's root privileges — fine here) and browse `http://<ip>`.

## Step 3 — Make it a system service

```bash
sudo cp deploy/systemd/eduinfo.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now eduinfo
sudo reboot
# after reboot:
curl http://<ip>/health        # the stack came back by itself
```

## Step 4 — Nightly backups

```bash
sudo cp deploy/systemd/eduinfo-backup.{service,timer} /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now eduinfo-backup.timer
systemctl list-timers eduinfo-backup.timer
sudo systemctl start eduinfo-backup.service   # run one immediately
ls /var/backups/eduinfo
```

Run the restore drill from Module 5 once **on the server**.

## Step 5 — Domain + HTTPS (public VPS only)

1. Point an `A` record of a (sub)domain at the server IP.
2. Easiest path: put [Caddy](https://caddyserver.com) in front — it obtains
   and renews Let's Encrypt certificates automatically. Add to
   `docker-compose.yml`:
   ```yaml
   caddy:
     image: caddy:2-alpine
     restart: unless-stopped
     ports: ["80:80", "443:443"]
     volumes:
       - ./deploy/Caddyfile:/etc/caddy/Caddyfile
       - caddy_data:/data
     networks: [appnet]
   ```
   with `deploy/Caddyfile`:
   ```
   yourdomain.example.com {
       reverse_proxy client:80
   }
   ```
   and remove the client's host `ports:` mapping (Caddy reaches it over the
   internal network). Add `caddy_data:` under `volumes:`.
3. Alternative (more classic sysadmin practice): host nginx + certbot.

## Step 6 — Deploy updates

Manual flow first — know it before automating:
```bash
ssh deploy@<ip>
cd /opt/eduinfo && git pull && docker compose up -d --build
```

Then automate: finish exercise 4.2 in `docs/03-ci-cd.md` so a push to
`main` deploys via SSH from GitHub Actions. Congratulations — that is a
complete CI/CD pipeline from laptop to production.

## Definition of done

- [ ] App reachable from another device / the internet
- [ ] `sudo reboot` → app returns without manual action
- [ ] Password SSH login rejected; root login rejected
- [ ] `ufw status` shows only 22/80/443 (and 8080 only if you chose it)
- [ ] A backup exists in `/var/backups/eduinfo` and you restored it once
- [ ] You can tail the app logs and the auth log and explain what you see
