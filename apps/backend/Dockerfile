# NestJS backend, built from the pnpm workspace root (build context = repo root).
FROM node:22-alpine
RUN corepack enable
WORKDIR /app

COPY . .
RUN pnpm install --frozen-lockfile && pnpm --filter @alarm-monitor/backend build

ENV NODE_ENV=production
EXPOSE 3001
CMD ["pnpm", "--filter", "@alarm-monitor/backend", "start:prod"]
