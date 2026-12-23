# AGENTS — AIDLC Motor (agnóstico)

Este repo contiene el **núcleo reusable** del motor AI-DLC. No pertenece a un dominio de negocio específico.

## Regla de oro

- No arrastres contexto de proyectos anteriores (nombres, rutas, datos, reglas de negocio).
- Separa siempre: **confirmado por usuario / observado / pendiente**.
- No inventes requisitos, eventos ni métricas.
- **Evidencia gráfica y de vídeo es obligatoria antes de pasar de fase** (registrada en `visual-evidence.json`).

## Estructura

- `engine/` — motor ejecutable y esquemas.
- `dashboard/` — dashboard de solo lectura.
- `prompts/` — comandos/prompts (`/intent`, `/onboarding`, `/question`).
- `templates/space/` — plantilla agnóstica para proyectos destino.
- `docs/` — manual y plan.

## Comandos

```sh
# Tests del engine
node --test engine/engine.test.mjs
node --test engine/execution-trace.test.mjs
```

## Comandos del motor (cuando se usa dentro de un proyecto)

Usar `intent-engine.mjs` (no editar `runtime-events.jsonl` / `intent-state.json` / gates a mano). La aprobación la ejecuta el usuario.

## Comandos de interacción

- `/onboarding` — analiza el workspace y genera perfil/estructura mínima (ver `prompts/onboarding.md`).
- `/question` — responde preguntas sobre el motor/estado con evidencia (ver `prompts/question.md`).
- `/intent` — crea/continúa intents (ver `prompts/intent-motor-prompt.md`).

## Al cambiar el motor

- Ejecuta tests del engine.
- No introduzcas acoplamientos a un proyecto concreto.
- Actualiza docs/prompts si cambia el comportamiento.
