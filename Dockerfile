FROM node:24-bookworm-slim AS base

ENV CHECKPOINT_DISABLE=1 \
    PRISMA_HIDE_UPDATE_MESSAGE=1

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        openssl ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app


FROM base AS tooling

COPY package*.json ./
RUN npm ci && npm cache clean --force

COPY prisma ./prisma
COPY prisma.config.mjs tsconfig.prisma.json ./  
COPY src ./src
COPY public ./public
COPY scripts ./scripts

RUN npm run build

CMD ["npm", "run", "db:migrate"]


FROM base AS runtime

COPY package*.json ./

RUN npm ci --omit=dev --ignore-scripts \
    && npm cache clean --force

COPY --from=tooling /app/dist/ ./

USER node

ENV HOST=0.0.0.0 \
    PORT=3000 \
    NODE_ENV=production

EXPOSE 3000

CMD ["node", "src/server.js"]