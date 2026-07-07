# ------------------------------------------------------------------
# Backend (Express + Mongoose) image
#
# Learning notes:
# - We use a small, pinned base image (alpine) to reduce attack surface.
# - Dependencies are installed in a separate layer so Docker can cache
#   them: package*.json rarely changes compared to source code.
# - The app runs as the unprivileged "node" user, never as root.
# - A HEALTHCHECK lets Docker/compose know if the app is actually alive,
#   not just "the process exists".
# ------------------------------------------------------------------
FROM node:22-alpine

WORKDIR /app

# Install only production dependencies, reproducibly, from the lockfile
COPY package*.json ./
RUN npm ci --omit=dev && npm cache clean --force

# Copy application source
COPY . .

# Drop privileges: the official node images ship a "node" user (uid 1000)
USER node

ENV NODE_ENV=production
ENV PORT=3001
EXPOSE 3001

# BusyBox wget ships with alpine, so no extra packages are needed
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget -qO- http://127.0.0.1:3001/health || exit 1

CMD ["node", "server.js"]
