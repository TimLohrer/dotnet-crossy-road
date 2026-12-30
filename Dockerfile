# --- build stage ---
FROM oven/bun:1 AS build
WORKDIR /app

COPY package.json bun.lockb* bun.lock* ./
RUN bun install --frozen-lockfile

COPY . .
RUN bun run build

# --- runtime stage ---
FROM oven/bun:1-slim AS runtime
WORKDIR /app

# svelte-adapter-bun keeps several packages external (cookie, @sveltejs/kit, ...).
# Install the full dependency tree from the lockfile, dev dependencies included (that is where @sveltejs/kit is),
# before NODE_ENV=production; "bun add" here used to pull the newest cookie, which no longer exports parse.
COPY package.json bun.lockb* bun.lock* ./
RUN bun install --frozen-lockfile

ENV NODE_ENV=production
ENV PORT=3000
ENV HOST=0.0.0.0

COPY --from=build /app/build ./build

EXPOSE 3000
CMD ["bun", "run", "build/index.js"]
