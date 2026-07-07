# Module 4 — DevSecOps

Goal: "shift security left" — catch security problems in the pipeline and
in configuration, not after a breach. Study `.github/workflows/security.yml`
alongside this doc.

## 1. The three scanner families in `security.yml`

### a) Secret scanning — Gitleaks
Finds credentials committed to the repo, **including old commits**
(that's why the job checks out with `fetch-depth: 0`).

Golden rule: a secret that ever touched git history is compromised —
**rotate it**; deleting the file is not enough.

**Exercise 1.1** — Run it locally:
```bash
docker run --rm -v "$(pwd):/repo" zricethezav/gitleaks:latest detect --source /repo -v
```
It will flag `Client/src/firebase/firebase.config.jsx`. Investigate: Firebase
*web* API keys are designed to be public (access is controlled by Firebase
security rules) — but this is exactly the judgment call DevSecOps is about.
Do the exercise anyway: move the values into `VITE_FIREBASE_*` env vars read
via `import.meta.env`, and add a `.gitleaks.toml` allowlist entry or restrict
the key in the Google console.

### b) Software Composition Analysis (SCA) — npm audit + Dependabot
Your code is a thin layer on top of hundreds of npm packages; most
vulnerabilities ship in dependencies.

```bash
cd Server && npm audit          # try it now
cd Client && npm audit
```

- CI runs this in the `dependency-audit` job — currently **non-blocking**
  (`|| true`) so learning isn't derailed by upstream noise.
- `.github/dependabot.yml` opens PRs that bump vulnerable packages weekly —
  for npm, GitHub Actions, and even the base images in the Dockerfiles.

**Exercise 1.2** — Make the audit blocking for `high` severity in
`security.yml` (remove `|| true`). If it fails, fix with `npm audit fix` or
document why a finding is a false positive for this app.

### c) Container scanning — Trivy
Scans OS packages + libraries inside the built images for known CVEs.

```bash
docker run --rm -v /var/run/docker.sock:/var/run/docker.sock \
  aquasec/trivy:latest image --severity HIGH,CRITICAL eduinfo-server:latest
```

**Exercise 1.3** — Read one Trivy finding end to end: the CVE ID, which
package introduced it, whether a fixed version exists. Decide: rebuild on a
newer base image, wait for upstream, or accept the risk. Write the decision
down — that's a real security workflow.

## 2. Hardening already in this repo — find and explain each

| Control | Where |
|---|---|
| Non-root container user | `Server/Dockerfile` → `USER node` |
| Minimal final image (no node, no sources) | `Client/Dockerfile` stage 2 |
| DB & API unreachable from host | `docker-compose.yml` (only client has `ports:`) |
| Security headers, hidden server version | `Client/nginx.conf` |
| Secrets via env, not code | `.env` + `.gitignore`, `.env.example` documents shape |
| SSH hardening, firewall, fail2ban | `scripts/setup-ubuntu-server.sh` |
| Least-privilege workflow token | `permissions: contents: read` in `security.yml` |

**Exercise 2.1** — For each row, break it in your head: what does an
attacker gain if that control is missing?

## 3. Application-level exercises (the "Dev" in DevSecOps)

1. **helmet** — add `app.use(require("helmet")())` to `Server/server.js`
   and compare `curl -I http://localhost:8080/health` before/after.
2. **Rate limiting** — add `express-rate-limit` to the login route and
   demonstrate the 429 with a bash `for` loop of curls.
3. **Password storage — a real vulnerability in this app.** Sign up a user,
   then look at the `users` collection
   (`docker compose exec mongo mongosh edudb --eval 'db.users.find()'`):
   passwords are stored in **plaintext**. `bcrypt` is in
   `Server/package.json` but never used! Fix `Server/Routes/user_route.js`:
   `bcrypt.hash()` on signup/update, `bcrypt.compare()` on login. Then
   explain why bcrypt beats plain sha256 for passwords (hint: cost factor).
4. **Input validation** — what happens if you POST garbage to
   `/api/users`? Add validation (e.g. `express-validator`) and return 400s.

## Rebuild challenge

Delete `.github/workflows/security.yml` and recreate the three scan jobs
from memory. Green Actions tab = done.
