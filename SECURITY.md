# Security Policy

This is a learning project, but it follows real-world security practices so
you can study them (see `docs/04-devsecops.md` for the full walkthrough).

## Automated checks

| Check | Tool | Where |
|---|---|---|
| Secret scanning | Gitleaks | `.github/workflows/security.yml` |
| Dependency audit (SCA) | npm audit + Dependabot | `security.yml`, `.github/dependabot.yml` |
| Container image scan | Trivy | `security.yml` |

## Known issues to fix as exercises

These are real findings in this codebase, kept on purpose as DevSecOps
exercises (each is explained in `docs/04-devsecops.md`):

1. **Firebase web config is committed** in
   `Client/src/firebase/firebase.config.jsx`. Firebase web API keys are not
   secret by design, but the exercise is to move them to `VITE_*` env vars
   and restrict the key in the Firebase console.
2. **Passwords are stored in plaintext** — `bcrypt` is a dependency of the
   server but is never called in `Server/Routes/user_route.js`. Fixing this
   is Exercise 3 in `docs/04-devsecops.md`.
3. **No rate limiting / helmet** on the Express API.
4. **`npm audit` is non-blocking** in CI — tighten it once the backlog is clean.

## Reporting a vulnerability

Open a GitHub issue describing the problem (this is a study project — no
private disclosure channel needed).
