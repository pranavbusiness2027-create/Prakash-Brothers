# Build from the repository root:  docker build -t factory-erp .
FROM node:22-slim
# pg_dump (for the Owner's "Run backup" button). Use the same major version as your database (Supabase/Neon: 16 or 17).
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates postgresql-client && rm -rf /var/lib/apt/lists/*
WORKDIR /app/server
COPY server/package*.json ./
RUN npm ci --omit=dev
COPY server/ ./
COPY database/ /app/database/
ENV NODE_ENV=production PORT=3000 MIGRATIONS_DIR=/app/database
EXPOSE 3000
USER node
CMD ["node", "src/index.js"]
