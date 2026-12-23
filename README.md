# AIDLC Motor (`aidlc-motor`)

Motor AI-DLC agnóstico para trabajar por intents en cualquier proyecto.

Este repo separa el **núcleo reusable** (engine, fases, esquemas, dashboard, prompts) de la **memoria de proyecto** (contexto, reglas y decisiones locales de cada repo). El objetivo es que cualquier persona pueda usarlo en su proyecto y que el mismo motor sirva en proyectos distintos sin arrastrar dominio.

> Estado: **propuesta/base inicial**. El núcleo está separado de la memoria de dominio de cada proyecto; queda pendiente validación/endurecimiento con uso real en varios proyectos.

## Qué incluye

- `engine/` — motor ejecutable (`intent-engine.mjs`), validación, esquemas y tests.
- `dashboard/` — dashboard de solo lectura (Angular) + scripts de generación/servidor.
- `prompts/` — prompts/comandos del motor:
  - `intent-motor-prompt.md` (ciclo `/intent`)
  - `onboarding.md` (comando `/onboarding`)
  - `question.md` (comando `/question`)
- `templates/space/` — plantilla agnóstica de espacio AI-DLC (`memory/`, `intents/`).
- `docs/` — plan de agnosticismo y manual de uso.

## Idea central

- **Core agnóstico**: proceso, fases, gates, trazabilidad, validación, visualización.
- **Perfil de proyecto**: stack, estructura, comandos reales, restricciones, fuentes, vocabulario.
- **Onboarding**: analiza el workspace y genera la base mínima + perfil (sin inventar negocio).
- **Question**: responde dudas sobre el motor usando la documentación y el estado real del repo.

## Arranque rápido

```sh
# 1) Instalar el motor en un proyecto nuevo (no pisa archivos existentes)
./scripts/bootstrap.sh /ruta/al/proyecto architecture-inception/aidlc

# 2) Abrir el proyecto destino y ejecutar /onboarding para completar el perfil
# 3) Crear/continuar intents con /intent

# Tests del motor (en este repo)
npm --prefix engine test
```

## Documentación

- [Plan de agnosticismo](docs/plan-agnostico.md)
- [Manual de uso](docs/manual-uso.md)
- [Comando /onboarding](prompts/onboarding.md)
- [Comando /question](prompts/question.md)
