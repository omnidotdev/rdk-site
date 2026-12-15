# syntax=docker/dockerfile:1

FROM oven/bun:1.4.4-alpine AS bun

# Build on the same Node image the app runs on, with Bun only installing
# packages. Nitro traces the server's dependencies into .output using the
# build runtime's module resolution: under Bun, `undici` and `ws` count as
# built-in modules, so a dependency needing either (jsdom needs undici) is
# left out of .output and fails on Node with "Cannot find module". The
# runtime image also keeps native modules built for the runtime's libc
FROM node:22-alpine AS base
COPY --from=bun /usr/local/bin/bun /usr/local/bin/bun
RUN ln -s /usr/local/bin/bun /usr/local/bin/bunx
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
# Run Vite with Node, never Bun, for the reason above
RUN node node_modules/vite/bin/vite.js build

# Bun doesn't properly resolve externalized Nitro packages (srvx, react-dom/server)
FROM node:22-alpine AS runner
WORKDIR /app
ENV NODE_ENV=production

COPY --from=builder /app/.output ./.output

EXPOSE 3000
CMD ["node", ".output/server/index.mjs"]
