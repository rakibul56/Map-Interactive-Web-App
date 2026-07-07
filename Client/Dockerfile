# ------------------------------------------------------------------
# Frontend (React + Vite) image — multi-stage build
#
# Learning notes:
# - Stage 1 ("build") has node + all devDependencies and produces the
#   static bundle in /app/dist.
# - Stage 2 only contains nginx + the static files. No node, no source
#   code, no node_modules — a much smaller and safer production image.
# - VITE_API_URL is a BUILD-time argument: Vite bakes env values into
#   the JS bundle. Default "" means "same origin", because nginx
#   proxies /api/* to the backend (see nginx.conf).
# ------------------------------------------------------------------

# ---------- Stage 1: build the static bundle ----------
FROM node:22-alpine AS build

WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY . .

ARG VITE_API_URL=""
ENV VITE_API_URL=${VITE_API_URL}

RUN npm run build

# ---------- Stage 2: serve with nginx ----------
FROM nginx:1.27-alpine

# Replace the default site config with ours (SPA routing + API proxy)
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Only the compiled static assets make it into the final image
COPY --from=build /app/dist /usr/share/nginx/html

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
  CMD wget -qO- http://127.0.0.1:80/ || exit 1

CMD ["nginx", "-g", "daemon off;"]
