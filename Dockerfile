# syntax=docker/dockerfile:1

FROM oven/bun:1.4.5@sha256:3aa040e5445efa09d75bb428a64ba50db13e2b3ac9b6b0c7f145615f62b2ee18 AS base
WORKDIR /app

# Vision demo, built from a pinned RDK commit and served at /demo/vision. Bump
# RDK_REF to ship a newer demo
FROM base AS vision-demo
ARG RDK_REF=d06fc3d1897205e21250977f701c6993794f854c
ADD https://codeload.github.com/omnidotdev/rdk/tar.gz/${RDK_REF} /tmp/rdk.tar.gz
RUN mkdir /rdk && tar -xzf /tmp/rdk.tar.gz -C /rdk --strip-components=1
WORKDIR /rdk
RUN bun install --frozen-lockfile
RUN cd apps/vision-demo && bunx vite build --base /demo/vision/ --outDir /vision-demo

# Build
FROM base AS builder
COPY package.json bun.lock ./
RUN bun install --frozen-lockfile
COPY . .
COPY --from=vision-demo /vision-demo ./public/demo/vision
RUN bun run build

# Bun doesn't properly resolve externalized Nitro packages (srvx, react-dom/server)
FROM node:22-alpine AS runner
WORKDIR /app
ENV NODE_ENV=production

COPY --from=builder /app/.output ./.output

EXPOSE 3000
CMD ["node", ".output/server/index.mjs"]
