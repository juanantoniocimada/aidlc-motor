# AIDLC Motor (`aidlc-motor`)

Motor AI-DLC agnóstico para trabajar por intents en cualquier proyecto.

Este repo separa el **núcleo reusable** (engine, fases, esquemas, dashboard, prompts) de la **memoria de proyecto** (contexto, reglas y decisiones locales de cada repo). El objetivo es que cualquier persona pueda usarlo en su proyecto y que el mismo motor sirva en proyectos distintos sin arrastrar dominio.

> Estado: **propuesta/base inicial**. El contenido específico de Ideal Casa no forma parte del núcleo; este repo parte de una extracción inicial y queda pendiente de validación/endurecimiento.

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

## Arranque rápido (propuesto)

```sh
# 1) Copiar/instalar el motor en tu proyecto (o usar este repo como base)
# 2) Ejecutar /onboarding para generar el perfil y la estructura AI-DLC
# 3) Crear/continuar intents con /intent

# Motor (desde la carpeta donde esté engine/)
npm --prefix engine test
```

## Documentación

- [Plan de agnosticismo](docs/plan-agnostico.md)
- [Manual de uso](docs/manual-uso.md)
- [Comando /onboarding](prompts/onboarding.md)
- [Comando /question](prompts/question.md)
