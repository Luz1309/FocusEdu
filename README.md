# FocusEdu

Plataforma SaaS freemium para que estudiantes de preparatoria en México organicen tareas, administren su tiempo y mantengan hábitos de estudio.

**Estado: Fase 0 (Fundaciones).** Hay base técnica y de seguridad; todavía no hay lógica de negocio (calendario, temporizador, hábitos, pagos llegan en la Fase 1).

## Qué incluye la Fase 0

| Área | Qué hay |
|---|---|
| Backend | NestJS + TypeScript estricto, configuración validada con Zod, errores tipados, OpenAPI en `/docs` (no en producción) |
| Seguridad | Auth0 (JWT), roles con denegar-por-defecto, límite de peticiones, `helmet`, logs sin credenciales |
| Multitenancy | Tenant global sembrado + Row-Level Security en PostgreSQL (ADR-0004) |
| Datos | `tenant`, `usuario`, `consentimiento_parental`, `audit_log` (append-only), `configuracion_plataforma` (feature flags) |
| Observabilidad | Logs JSON con `x-request-id`, Sentry opcional, `/health/live` y `/health/ready` |
| Calidad | Pruebas unitarias, de la cadena de seguridad, SQL de RLS e integración con Prisma; CI en GitHub Actions |
| Decisiones | `adr/0001` … `adr/0008` |

## Requisitos

Node 20+, Docker (para PostgreSQL 15 y Redis locales).

## Puesta en marcha local

```bash
cp .env.example .env            # ajusta AUTH0_DOMAIN y AUTH0_AUDIENCE
docker compose up -d            # PostgreSQL 15 (crea el rol focusedu_app) + Redis
npm install
npx prisma generate --schema apps/backend/prisma/schema.prisma
npx prisma migrate deploy --schema apps/backend/prisma/schema.prisma   # usa DIRECT_URL
npm run prisma:seed -w apps/backend                                     # feature flags iniciales
npm run start:dev -w apps/backend
```

Comprueba que responde: `curl localhost:3000/health/ready`.

> **Dos conexiones a propósito.** `DATABASE_URL` usa el rol `focusedu_app` (sin superusuario) para que RLS siempre aplique; `DIRECT_URL` usa el propietario y solo sirve para migrar y sembrar. Ver ADR-0004.

## Pruebas

```bash
npm run lint
npm run typecheck
npm test                  # unitarias + cadena de seguridad (sin base de datos)
npm run test:integration  # Prisma + RLS (requiere PostgreSQL migrado)
psql "$DIRECT_URL" -v ON_ERROR_STOP=1 -f apps/backend/test/sql/verify_rls.sql
```

## Estructura

```
apps/backend/        API NestJS (src/, prisma/, test/)
apps/frontend/       marcador (Fase 1)
modules/*  shared/*  reservados para la Fase 1 (ver ADR-0001)
adr/                 decisiones de arquitectura
docker/initdb/       rol de la aplicación para PostgreSQL local y CI
```

## Pendiente antes de salir de la Fase 0

Ver `docs/FASE-0-PENDIENTES.md`.
