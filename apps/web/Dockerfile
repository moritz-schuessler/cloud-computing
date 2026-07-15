# Next.js static export, built from the pnpm workspace root (build context = repo root).
FROM node:22-alpine AS builder
RUN corepack enable
WORKDIR /app

# Browser-visible API URL when frontend and backend run on different origins.
ARG NEXT_PUBLIC_API_URL=http://localhost:3001
ENV NEXT_PUBLIC_API_URL=$NEXT_PUBLIC_API_URL

COPY . .
RUN pnpm install --frozen-lockfile && pnpm --filter @alarm-monitor/web build

FROM node:22-alpine
RUN npm install -g serve@14
WORKDIR /app
COPY --from=builder /app/apps/web/out ./out

EXPOSE 3000
CMD ["serve", "-s", "out", "-l", "3000"]
