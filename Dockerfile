# ---- Frontend build stage ----
FROM node:20-alpine AS frontend-build

WORKDIR /frontend

COPY frontend/package*.json ./
RUN npm ci

ENV VITE_API_URL=

COPY frontend ./
RUN npm run build   # outputs to /frontend/dist


# ---- Backend build stage ----
FROM node:20-alpine AS base

WORKDIR /app

COPY backend/package*.json ./
COPY backend/prisma ./prisma

RUN npm ci

COPY backend/tsconfig.json ./
COPY backend/src ./src

RUN npm run build && npx prisma generate

# bring in the built frontend
COPY --from=frontend-build /frontend/dist ./frontend-dist

ENV FRONTEND_DIR=/app/frontend-dist

EXPOSE 4000

CMD ["sh", "-c", "npm run db:migrate:deploy && npm run seed:google-config:docker && node dist/server.js"]