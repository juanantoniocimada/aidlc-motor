# Plan esquemático: hacer agnóstico el motor AI-DLC

## Objetivo

Que cualquier proyecto pueda usar el mismo motor sin arrastrar datos, rutas, vocabulario ni decisiones de otro proyecto (p. ej. Ideal Casa).

## Principio de separación

| Capa | Qué contiene | Reutilizable | Dónde vive |
|---|---|---:|---|
| **Core** | engine, esquemas, lifecycle/gates, reglas de proceso, dashboard, prompts base | Sí | `engine/`, `dashboard/`, `prompts/`, `templates/space/memory/phases/` |
| **Perfil de proyecto** | stack, comandos, estructura, restricciones, fuentes, convenciones | No (por proyecto) | `AGENTS.md` del proyecto + `aidlc/spaces/<space>/memory/project-profile.md` |
| **Memoria de dominio** | visión, glosario, reglas de negocio, fuentes legacy, decisiones de dominio | No (por proyecto/dominio) | `aidlc/spaces/<space>/memory/` (archivos explícitos) |
| **Estado de intents** | intents, audit, eventos, backlog, evidencia | No (por intent) | `aidlc/spaces/<space>/intents/` |

## Estado observado (base actual)

- **Ya portable (base):** `intent-motor-prompt.md` incluye contrato portable/adaptable; `engine/` y esquemas son mayormente genéricos.
- **Acoplado hoy (a extraer):** `AGENTS.md` de workspace concreto; memoria con archivos de dominio Ideal Casa (`vision-migracion`, `fuente-legacy-datos`, `entornos-locales`); intents existentes de dominio; datos generados del dashboard (`intents.json`/mapa) con contenido real.

## Esquema de agnosticismo

```text
aidlc-motor/ (core)
├── engine/                      # núcleo ejecutable (validar/transicionar/gates)
├── dashboard/                   # UI read-only + generadores
├── prompts/
│   ├── intent-motor-prompt.md   # /intent
│   ├── onboarding.md            # /onboarding (NUEVO)
│   └── question.md              # /question (NUEVO)
├── templates/
│   ├── AGENTS.template.md       # plantilla por proyecto
│   └── space/
│       ├── memory/
│       │   ├── README.md
│       │   ├── project-profile.md   # generado por onboarding
│       │   ├── phases/*             # core de fases
│       │   └── schemas/*            # core de schemas de memoria
│       └── intents/.gitkeep
└── docs/

Proyecto destino (cualquier repo)
├── AGENTS.md                    # reglas locales (generado/adaptado)
└── architecture-inception/aidlc/
    ├── engine/                  # copia o referencia al core
    ├── dashboard/               # copia o referencia al core
    └── spaces/default/
        ├── memory/
        │   ├── project-profile.md   # OBSERVADO/CONFIRMADO/PENDIENTE
        │   ├── phases/*             # core
        │   └── <dominio>.md         # solo si aplica
        └── intents/
```

## Trabajo por fases (propuesto)

### Fase A — Extraer núcleo
- [ ] Inventariar referencias de dominio en prompts/docs/engine/dashboard.
- [ ] Sustituir referencias hardcodeadas por variables de perfil/convenciones.
- [ ] Mantener `phases/` y `schemas/` como core único.
- [ ] Definir contrato de "perfil de proyecto" (campos mínimos).

### Fase B — Onboarding (`/onboarding`)
- [ ] Comando que inspecciona workspace (solo lectura).
- [ ] Detecta: lenguajes, package managers, estructura, README/AGENTS, tests/build/lint, servicios, CI.
- [ ] Genera: `project-profile.md`, estructura AI-DLC mínima, `AGENTS.md` (o propuesta de parche) sin inventar negocio.
- [ ] Modo seguro: si ya existe AI-DLC, no pisa; propone diff/merge.

### Fase C — Question (`/question`)
- [ ] Comando para responder sobre el motor: fases, gates, comandos, estado de un intent, "qué falta".
- [ ] Fuente: docs del motor + `intent-lifecycle.json` + `phase-gate-policy.json` + estado real (`intent-engine status/validate`).
- [ ] Responde con evidencia (archivos/comandos), separando observado/pendiente.

### Fase D — Dashboard agnóstico
- [ ] Dashboard lee solo del espacio activo (ya es la intención) y arranca vacío sin datos de ejemplo.
- [ ] Quitar supuestos de proyecto en textos/branding; configurar nombre del proyecto por perfil.
- [ ] Mantener generación (`generate-intents`, `generate-map`, `watch-intents`) portable.

### Fase E — Distribución
- [ ] Definir modo de uso: plantilla de repo, copia de `engine+dashboard`, o paquete instalable.
- [ ] Versionado del core y guía de actualización (sin romper intents existentes).
- [ ] Pruebas del engine + smoke test del dashboard.

## Contrato del perfil de proyecto (mínimo)

Campos propuestos (generados por `/onboarding`, confirmados por usuario):

- `name` / `description` (observado)
- `repoRoot` / `aidlcRoot`
- `stack[]` (observado)
- `components[]` (ruta, tipo, comandos de test/build/run)
- `constraints[]` (confirmado/observado)
- `domainDocs[]` (si existen)
- `validationCommands[]`
- `notesPending[]` (lo que no se pudo inferir)

## Reglas de seguridad del agnosticismo

- No copiar datos de negocio entre proyectos.
- No asumir nombres de carpetas (`frontend/backend/admin`) sin observarlos.
- No ejecutar acciones destructivas en onboarding.
- Si falta contexto, crear estructura mínima y marcar `PENDIENTE`.
- `runtime-events.jsonl` sigue siendo fuente de verdad; el core no cambia por proyecto.
