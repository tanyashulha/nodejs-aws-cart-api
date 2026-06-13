# syntax=docker/dockerfile:1

# Build stage: install dependencies and compile TypeScript
FROM node:20-alpine AS builder

WORKDIR /app

# Dependency install is isolated from source so npm ci stays cached when .ts files change
COPY package.json package-lock.json ./
RUN --mount=type=cache,target=/root/.npm \
    npm ci

COPY nest-cli.json tsconfig.json tsconfig.build.json ./
COPY src ./src
RUN npm run build \
    && npm prune --omit=dev \
    && npm cache clean --force

# Production stage: copy only compiled output and production dependencies
FROM node:20-alpine AS production

WORKDIR /app

ENV NODE_ENV=production

COPY --from=builder /app/package.json ./
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/dist ./dist

USER node

EXPOSE 8080

CMD ["node", "dist/main"]
