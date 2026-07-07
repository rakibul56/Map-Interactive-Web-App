# Module 5 — Day-2 Operations: Monitoring, Logs, Backups

"Day 2" = everything after the first deploy: keeping the app healthy,
diagnosing problems, and surviving disasters.

## 1. Health checks — three layers in this repo

1. **Application**: `GET /health` in `Server/server.js` reports process
   uptime *and* database connectivity (a process can be up while its DB is
   down — that's why the endpoint checks `mongoose.connection.readyState`).
2. **Container**: `HEALTHCHECK` in both Dockerfiles → `docker compose ps`
   shows `(healthy)`; compose uses it to order startup (`condition:
   service_healthy`).
3. **External**: `scripts/healthcheck.sh` probes from *outside*, the way a
   user would. Internal checks can't see a broken firewall or dead nginx.

**Exercise 1.1** — Stop mongo (`docker compose stop mongo`) and watch the
layers react: `curl localhost:8080/health` (503), `docker compose ps`
(server flips to unhealthy after ~90s), `./scripts/healthcheck.sh` (exit 1
— check with `echo $?`). Start it again and watch recovery.

## 2. Logs

Containers log to stdout/stderr; Docker collects them:

```bash
docker compose logs -f              # everything, follow mode
docker compose logs --since 10m server
docker compose logs client | grep " 404 "   # nginx access log lines
```

**Exercise 2.1** — Generate traffic (click around the app), then use the
nginx access log to answer: which endpoint is called most? any 4xx/5xx?
(`awk`, `sort`, `uniq -c` from Module 1 are exactly the tools.)

**Exercise 2.2** — Unbounded logs fill disks — a classic outage cause.
Configure Docker's log rotation in `/etc/docker/daemon.json`:
```json
{ "log-driver": "json-file", "log-opts": { "max-size": "10m", "max-file": "3" } }
```
For plain log *files* written by cron jobs, `deploy/logrotate/eduinfo` does
the same job — read it and run `logrotate --debug` on it.

## 3. Backups — the drill matters more than the script

Study `scripts/backup-mongo.sh` (dump → copy out → rotate old backups) and
`scripts/restore-mongo.sh`.

**Exercise 3.1 — full disaster drill.** This is the most valuable exercise
in this module:

```bash
make backup                     # 1. take a backup, note the folder name
make clean                      # 2. DISASTER: deletes the db volume
make up                         # 3. stack is up but the map is empty
make restore DIR=backups/<ts>   # 4. restore
make health                     # 5. verify, then check the map in the browser
```

**Exercise 3.2** — Automate it: install
`deploy/systemd/eduinfo-backup.service` + `.timer` on a Linux machine and
verify with `systemctl list-timers`. Where do backups land? (Read the
`Environment=` lines.)

**Exercise 3.3** — The 3-2-1 rule (3 copies, 2 media, 1 offsite): this
setup keeps backups on the same disk as the database. Extend the script to
`rsync` the dump to another machine or an object store.

## 4. Resource monitoring

```bash
docker stats                    # live CPU/mem per container
docker system df                # disk used by images/volumes
./scripts/server-report.sh      # host-level one-pager
```

**Exercise 4.1** — Cap the server container: add
`mem_limit: 256m` to the server service, then find the memory ceiling in
`docker stats`.

**Exercise 4.2 (stretch)** — Add a `prometheus` + `grafana` service pair to
the compose file and graph container metrics via `cadvisor`. This is the
bridge to real observability stacks.

## Rebuild challenge

Delete `scripts/backup-mongo.sh` and `scripts/restore-mongo.sh`; rewrite
them and prove they work by running the full disaster drill again.
