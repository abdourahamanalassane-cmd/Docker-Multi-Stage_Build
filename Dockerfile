# -------- Stage 1: Build front --------
FROM node:20-slim AS front-build

# Créer un utilisateur dédié frontend
RUN groupadd -r frontend && useradd -r -g frontend frontend

WORKDIR /front

COPY front/package*.json ./

RUN npm ci

COPY front/ .
RUN npm run build

USER frontend

# -------- Stage 2: build back --------

FROM node:20-slim AS back-build


RUN groupadd -r backend && useradd -r -g backend backend

WORKDIR /back
COPY back/package*.json ./
RUN npm ci
COPY back/ .

# -------- Stage 3: deploiement release --------

FROM node:20-slim

RUN groupadd -r backend && useradd -r -g backend backend

WORKDIR /app

# Copier backend

COPY --from=back-build /back /app/back

# Copier  fronteend 
COPY --from=front-build /front/dist /app/back/public

RUN chown -R backend:backend /app
USER backend

EXPOSE 8080


# Healthcheck 
HEALTHCHECK --interval=30s --timeout=10s --start-period=10s --retries=3 \
    CMD curl -f http://localhost:8080/api/hello || exit 1


CMD ["node", "back/index.js"]

