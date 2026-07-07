# Module 3 — CI/CD with GitHub Actions

Goal: understand pipelines-as-code and be able to write a workflow from a
blank file.

## 1. Concepts

- **CI (Continuous Integration):** every push runs automated checks
  (lint, build, test) so broken code is caught in minutes, not in prod.
- **CD (Continuous Delivery/Deployment):** the pipeline produces (and
  optionally ships) a deployable artifact — here, Docker images.
- **Pipeline as code:** the workflow lives in the repo
  (`.github/workflows/ci.yml`), reviewed and versioned like any other code.

## 2. Anatomy of `ci.yml`

Open `.github/workflows/ci.yml` and map these terms to the file:

| Term | In the file |
|---|---|
| Trigger | `on: push / pull_request / workflow_dispatch` |
| Job | `lint-client`, `build-client`, `check-server`, `docker-build` |
| Runner | `runs-on: ubuntu-latest` (a fresh VM per job) |
| Step | each `- uses:` / `- run:` entry |
| Dependency between jobs | `needs: [lint-client, check-server]` |
| Cache | `cache: npm` in setup-node |
| Artifact | `actions/upload-artifact` uploading `Client/dist` |

Key insight: jobs run **in parallel** on separate machines; only `needs`
creates ordering. That's why every job repeats `checkout` + `setup-node`.

## 3. Watch it run

1. Push any branch / open a PR → GitHub → **Actions** tab.
2. Click a run, expand steps, read the logs top to bottom once. Seriously —
   reading a full log once demystifies CI forever.

**Exercise 3.1** — Break it on purpose: add an unused variable to
`Client/src/App.jsx`, push, and watch `lint-client` fail (the client lints
with `--max-warnings 0`). Fix it, push again, watch it go green.

**Exercise 3.2** — Second run vs first run: compare the "Install
dependencies" step duration with and without a warm npm cache.

**Exercise 3.3** — Add a job. Write a `compose-smoke-test` job that:
1. checks out the code,
2. runs `docker compose up -d --build`,
3. polls `curl --retry 10 --retry-delay 3 --retry-all-errors -f http://localhost:8080/health`,
4. runs `docker compose down -v`.
This turns your CI into a real end-to-end test.

## 4. Toward CD: publishing images

Currently `docker-build` only *builds* images to validate the Dockerfiles.
The natural next step is pushing them to GitHub Container Registry (GHCR):

```yaml
- uses: docker/login-action@v3
  with:
    registry: ghcr.io
    username: ${{ github.actor }}
    password: ${{ secrets.GITHUB_TOKEN }}
- run: |
    docker tag eduinfo-server:ci ghcr.io/${{ github.repository_owner }}/eduinfo-server:${{ github.sha }}
    docker push ghcr.io/${{ github.repository_owner }}/eduinfo-server:${{ github.sha }}
```

**Exercise 4.1** — Add image publishing on pushes to `main` only
(hint: `if: github.ref == 'refs/heads/main'`). Tag with both `latest` and
the commit SHA, and explain why SHA tags matter for rollbacks.

**Exercise 4.2 (capstone preview)** — On your VPS, deploying then becomes:
`docker compose pull && docker compose up -d`. Sketch a deploy job that does
this over SSH (look up `appleboy/ssh-action`), and think about what could go
wrong (secrets, downtime, migrations).

## 5. The Makefile connection

`Makefile` is "CI for your laptop": the same commands (`make lint`,
`make build`, `make health`) work locally and could be called from the
workflow, keeping local and CI behavior identical.

## Rebuild challenge

Delete `.github/workflows/ci.yml` and rewrite it from an empty file. You
know it works when the Actions tab is green again.
