# Production multi-stage Dockerfile for MERP Async Worker (BullMQ / Video / PDF)
FROM node:20-alpine AS base
RUN apk add --no-cache ffmpeg
WORKDIR /app

FROM base AS deps
COPY package.json package-lock.json* pnpm-lock.yaml* yarn.lock* ./
RUN \
  if [ -f pnpm-lock.yaml ]; then corepack enable pnpm && pnpm install --frozen-lockfile; \
  elif [ -f yarn.lock ]; then yarn --frozen-lockfile; \
  elif [ -f package-lock.json ]; then npm ci; \
  else npm install; fi

FROM base AS builder
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY . .
RUN \
  if [ -f pnpm-lock.yaml ]; then corepack enable pnpm && pnpm run build && pnpm prune --prod; \
  elif [ -f yarn.lock ]; then yarn build; \
  else npm run build && npm prune --omit=dev; fi

FROM base AS runner
WORKDIR /app
ENV NODE_ENV=production

RUN addgroup --system --gid 1001 nodejs && \
    adduser --system --uid 1001 merpworker

COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder --chown=merpworker:nodejs /app/dist ./dist
COPY --from=builder --chown=merpworker:nodejs /app/package.json ./package.json

USER merpworker
CMD ["node", "dist/worker.js"]
