# ---------- Stage 1: build the website ----------
FROM node:22-alpine AS builder
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npm run build

# ---------- Stage 2: small image that only runs it ----------
FROM node:22-alpine
# Install the latest Alpine security patches (e.g. OpenSSL)
RUN apk upgrade --no-cache
# Remove npm/npx: not needed to run the site, and they carry known vulnerabilities
RUN rm -rf /usr/local/lib/node_modules/npm /usr/local/bin/npm /usr/local/bin/npx
WORKDIR /app
ENV NODE_ENV=production
ENV PORT=8080
ENV HOSTNAME=0.0.0.0
COPY --from=builder --chown=node:node /app/.next/standalone ./
COPY --from=builder --chown=node:node /app/.next/static ./.next/static
COPY --from=builder --chown=node:node /app/public ./public
# Run as a normal user, not root
USER node
EXPOSE 8080
CMD ["node", "server.js"]
