# syntax=docker/dockerfile:1@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183

FROM oven/bun:1.4.4@sha256:1d22548f177f4ff38e0c15baa3c2c46c6c2060ba2d1bc573bb4720b407548f1d AS base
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
FROM node:22-alpine@sha256:4e5e4d771c83a7427bf92fa7706b43a3bb0e0374ff2583319a4af2e46e05e694 AS runner
WORKDIR /app
ENV NODE_ENV=production

COPY --from=builder /app/.output ./.output

EXPOSE 3000
CMD ["node", ".output/server/index.mjs"]
