# Guía de contribución

## Flujo

1. Una rama por historia o tarea. Pull request hacia `main`.
2. El PR debe pasar CI (lint, tipos, pruebas, RLS). **Activa la protección de la rama `main` en GitHub** (Settings → Branches → "Require status checks": `verify`); sin ella el workflow avisa pero no bloquea el merge.
3. Toda decisión técnica relevante lleva un ADR en `adr/` (siguiente número libre).

## Commits y trazabilidad

Commits convencionales con el código de trazabilidad de la historia entre corchetes:

```
feat(organizacion): crear actividad académica [A1.1.1]
fix(auth): rechazar token sin sub [F0]
```

Las tareas de infraestructura de la Fase 0 usan `[F0]`. Las historias de negocio conservan sus códigos (A1.1.1, A7.1.2, …) en issues, commits y comentarios clave.

## Reglas obligatorias (resumen de la sección 9)

- La lógica de negocio vive solo en servicios de dominio. Los controladores no consultan la base de datos.
- Entrada validada con Zod (`ZodValidationPipe`); errores con la jerarquía `DomainError`.
- Dependencias externas detrás de una interfaz con token de inyección (ver `src/auth/ports.ts`).
- Fechas en UTC, dinero en centavos (ADR-0002).
- Webhooks y pagos idempotentes.
- Nada de secretos en el repositorio; configuración por variables de entorno.

## Reglas de seguridad y datos

- **Rutas:** toda ruta autenticada debe declarar `@Roles(...)`; una ruta sin él devuelve 403. Las abiertas llevan `@Public()` y deben justificarse en el PR.
- **Consultas:** usa siempre `prisma.withTenant(tx => …)` (o `withSystem` con justificación). Nunca uses el cliente de Prisma directamente fuera de esos métodos.
- **Tabla nueva con datos de usuario** (checklist del PR):
  - [ ] Tiene `tenant_id uuid NOT NULL` con llave foránea a `tenant`.
  - [ ] La migración hace `GRANT` al rol `focusedu_app` (solo los privilegios necesarios).
  - [ ] La migración hace `ENABLE` y `FORCE ROW LEVEL SECURITY` y crea la política `aislamiento_tenant`.
  - [ ] Las invariantes que Prisma no expresa (índices parciales, CHECK, triggers) están en SQL y documentadas en un ADR.
  - [ ] `verify_rls.sql` sigue pasando (falla si olvidas el RLS).
- **Migraciones:** reproducibles; evita editar una migración ya aplicada, crea una nueva.
- **Datos personales de menores:** no los incluyas en logs ni en `audit_log.metadata`; usa identificadores.

## Definición de terminado

Ver sección 12 del prompt de construcción: criterios de aceptación automatizados, pruebas del dominio, pruebas de integración por invariante (incluida concurrencia), revisión de seguridad por rol y tenant, accesibilidad AA, migraciones reversibles, documentación y ADRs al día, y despliegue en staging.
