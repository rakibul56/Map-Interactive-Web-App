# DevOps / DevSecOps / Linux Learning Plan

This repository is your **learning lab**: a real full-stack app
(React + Vite frontend, Express API, MongoDB) that you will operate like a
production system. Everything below is already implemented in this repo so
you can **study a working example first, then delete it and rebuild it
yourself** — that second step is where the learning happens.

## How to use this repo

1. Read the module doc in `docs/`.
2. Study the corresponding files in the repo (every config file has
   `# Learning notes` comments explaining *why*, not just *what*).
3. Do the exercises at the end of each module.
4. **Rebuild challenge:** delete the file(s) the module covers, and recreate
   them from memory. Compare with `git diff`, then `git checkout -- <file>`
   to restore.

## The map

| Phase | Topic | Module doc | Files to study |
|---|---|---|---|
| 1 | Linux & shell basics | `docs/01-linux-basics.md` | `scripts/*.sh`, `deploy/systemd/*`, `deploy/logrotate/*` |
| 2 | Docker & containers | `docs/02-docker.md` | `Server/Dockerfile`, `Client/Dockerfile`, `Client/nginx.conf`, `docker-compose.yml` |
| 3 | CI/CD | `docs/03-ci-cd.md` | `.github/workflows/ci.yml`, `Makefile` |
| 4 | DevSecOps | `docs/04-devsecops.md` | `.github/workflows/security.yml`, `.github/dependabot.yml`, `SECURITY.md` |
| 5 | Ops: monitoring, logs, backups | `docs/05-monitoring-logging.md` | `scripts/backup-mongo.sh`, `scripts/healthcheck.sh`, `deploy/systemd/eduinfo-backup.*` |
| 6 | Real deployment (capstone) | `docs/06-deployment-capstone.md` | `scripts/setup-ubuntu-server.sh`, `deploy/systemd/eduinfo.service` |

## Suggested 8-week schedule

Adjust freely — the phases build on each other, so keep the order.

### Weeks 1–2 · Phase 1: Linux & the shell
- Navigate, inspect and manage a Linux system: processes, permissions,
  services, logs, cron/systemd timers.
- Deliverable: run `scripts/server-report.sh`, understand every command in
  it, then extend it with one new section.

### Weeks 3–4 · Phase 2: Docker
- Images vs containers, layers/caching, multi-stage builds, networks,
  volumes, healthchecks, compose.
- Deliverable: `docker compose up -d` brings up the whole app at
  http://localhost:8080; you can explain what every line of
  `docker-compose.yml` does.

### Week 5 · Phase 3: CI/CD
- Pipelines as code, jobs/steps, caching, artifacts, build gates.
- Deliverable: push a branch, open a PR, watch the `CI` workflow run;
  then intentionally break the lint step and watch it fail.

### Week 6 · Phase 4: DevSecOps
- Shift-left security: secret scanning, dependency audits (SCA),
  container scanning, hardening (non-root containers, headers, firewall).
- Deliverable: read a Trivy report from the `Security` workflow and fix
  (or consciously accept) one finding.

### Week 7 · Phase 5: Day-2 operations
- Health endpoints, log management, backup + restore drills.
- Deliverable: `make backup`, drop the database on purpose
  (`make clean && make up`), restore it, and verify the map still works.

### Week 8 · Phase 6: Capstone — deploy to a real server
- Rent the cheapest VPS you can find (or use a local VM), run
  `scripts/setup-ubuntu-server.sh`, deploy with compose + systemd,
  point a domain at it, add HTTPS.
- Deliverable: the app running on the public internet, surviving a reboot.

## Where to go after this repo

- Kubernetes (convert `docker-compose.yml` into manifests — great exercise)
- Terraform / IaC (provision the VPS from code instead of clicking)
- Observability stacks (Prometheus + Grafana scraping `/health`)
- A registry + versioned releases (push images from CI, deploy by tag)
