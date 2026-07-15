# Next.js frontend, built from the pnpm workspace root (build context = repo root).
FROM node:22-alpine
RUN corepack enable
WORKDIR /app

# next.config rewrites() bake the backend URL at build time, so it must be set here.
ARG BACKEND_URL=http://backend:3001
ENV BACKEND_URL=$BACKEND_URL

COPY . .
RUN pnpm install --frozen-lockfile && pnpm --filter @alarm-monitor/web build

ENV NODE_ENV=production
EXPOSE 3000
CMD ["pnpm", "--filter", "@alarm-monitor/web", "start"]
