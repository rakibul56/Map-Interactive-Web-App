# Module 2 — Docker & Containers

Goal: understand every line of this repo's Dockerfiles and compose file,
and be able to rebuild them from scratch.

## 1. Mental model

- **Image** = a frozen filesystem + metadata (like a class).
- **Container** = a running instance of an image (like an object).
- **Layer** = each Dockerfile instruction adds a cached layer. Order
  matters: put rarely-changing things (dependency install) before
  frequently-changing things (source code).

## 2. Study the backend image

Open `Server/Dockerfile`. Key ideas to verify you understand:

1. Why `COPY package*.json ./` + `npm ci` **before** `COPY . .`?
   → Try it: change a comment in `server.js` and rebuild. The npm layer
   is cached ("CACHED" in the output). Now touch `package.json` and
   rebuild — the install reruns.
2. Why `npm ci --omit=dev` instead of `npm install`?
3. Why `USER node`?
4. What does `HEALTHCHECK` actually run, and where do you see the result?
   → `docker ps` shows `(healthy)` / `(unhealthy)`.

```bash
cd Server
docker build -t eduinfo-server .
docker image ls eduinfo-server         # note the size
docker run --rm -e MONGODB_URI=mongodb://host.docker.internal:27017/edudb -p 3001:3001 eduinfo-server
```

## 3. Study the frontend image (multi-stage)

Open `Client/Dockerfile`. It has **two** `FROM` lines:

- Stage 1 (`node:22-alpine`): installs devDependencies, runs `vite build`.
- Stage 2 (`nginx:1.27-alpine`): copies ONLY `dist/` out of stage 1.

**Exercise 3.1** — Build it and compare sizes:
```bash
cd Client
docker build -t eduinfo-client .
docker image ls | head -5
```
The nginx image should be ~50MB while a node image with node_modules is
hundreds of MB. That difference is the whole point of multi-stage builds.

**Exercise 3.2** — `VITE_API_URL` is a build ARG, not a runtime env var.
Why can't the React app read environment variables at runtime?
(Hint: where does the JS actually execute?)

## 4. nginx as reverse proxy

Open `Client/nginx.conf`. The browser talks to **one origin** (nginx), and
nginx forwards `/api/*` to the `server` container. Benefits:
- no CORS configuration needed,
- the API and DB are not exposed to the host at all,
- one place to add TLS, caching and security headers.

**Exercise 4.1** — Explain the `try_files $uri $uri/ /index.html;` line.
What happens to `http://localhost:8080/EduInfoFinder` without it? Test it:
comment the line out, rebuild, and refresh the page on a client route.

## 5. Compose: the whole stack

Open `docker-compose.yml` and read the header comment. Then:

```bash
cp .env.example .env
docker compose up -d --build
docker compose ps                # wait for mongo (healthy)
curl http://localhost:8080/health
# seed the map data (one time):
curl "http://localhost:8080/api/test/v1"
docker compose logs -f server    # watch the seeding
```

Open http://localhost:8080 — the full app runs from containers.

**Exercise 5.1** — Networking. Run
`docker compose exec server wget -qO- http://mongo:27017` — why does the
hostname `mongo` resolve? Now try `curl localhost:27017` from your host —
why does it fail? (Check the `ports:` sections.)

**Exercise 5.2** — Persistence. `docker compose down`, then `up -d` — data
survives. `docker compose down -v`, then `up -d` — data is gone. Find the
line in the compose file responsible, and re-seed.

**Exercise 5.3** — Readiness. Remove the `depends_on.condition` block from
the server service and restart the stack a few times. What error can appear
in the server logs, and why?

## Rebuild challenge

`git rm` both Dockerfiles, `nginx.conf` and `docker-compose.yml` (in a
branch!). Rebuild them from scratch until `docker compose up -d` gives you a
working app again. This is the single best Docker exercise in this repo.
