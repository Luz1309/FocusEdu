# Imagen del backend. Contexto de build: la raíz del monorepo.
#   docker build -t focusedu-backend .
# Las migraciones NO se ejecutan al arrancar: córrelas como tarea aparte con DIRECT_URL
# (`npx prisma migrate deploy`) antes de desplegar una versión nueva.

FROM node:20-slim AS build
WORKDIR /app
RUN apt-get update && apt-get install -y --no-install-recommends openssl ca-certificates \
    && rm -rf /var/lib/apt/lists/*
COPY package.json package-lock.json ./
COPY apps/backend/package.json apps/backend/
RUN npm ci
COPY apps/backend apps/backend
# prisma generate + nest build
RUN npm run build -w apps/backend

FROM node:20-slim AS runtime
WORKDIR /app
ENV NODE_ENV=production
RUN apt-get update && apt-get install -y --no-install-recommends openssl ca-certificates \
    && rm -rf /var/lib/apt/lists/*
# Se copia node_modules completo (incluye el cliente de Prisma generado). Optimización pendiente:
# imagen más pequeña con `npm ci --omit=dev` + `prisma generate` en la etapa final.
COPY --from=build /app/node_modules node_modules
COPY --from=build /app/apps/backend/node_modules apps/backend/node_modules
COPY --from=build /app/apps/backend/dist apps/backend/dist
COPY --from=build /app/apps/backend/package.json apps/backend/package.json
USER node
WORKDIR /app/apps/backend
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
  CMD node -e "fetch('http://localhost:'+(process.env.PORT||3000)+'/health/live').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"
CMD ["node", "dist/main.js"]
