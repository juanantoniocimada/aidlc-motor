# Comando `/question` — AIDLC Motor

## Propósito

Responder preguntas sobre el motor AI-DLC y sobre el estado real de los intents del proyecto, usando evidencia del repo (no memoria difusa).

## Cuándo usarlo

- `/question ¿cómo funciona el motor?`
- `/question ¿en qué fase está el intent X?`
- `/question ¿qué falta para pasar de fase?`
- `/question ¿qué significa el gate <id>?`
- `/question ¿qué comandos debo ejecutar?`
- `/question ¿dónde se registra la aprobación?`

## Reglas

- **Read-only**: no modifica archivos ni estado.
- **Evidencia primero**: citar rutas/archivos/comandos usados.
- **Estado verificable**: para estado de intents, usar `intent-engine status/validate` y/o leer `runtime-events.jsonl`, `checklist-fase-actual.json`, `audit.md`.
- **No inventar**: si no hay evidencia, decir `NO_DISPONIBLE` / `PENDIENTE`.
- **Separar**: observado vs pendiente vs confirmado.
- **Concreto**: responder primero la pregunta, luego el siguiente paso.

## Fuentes (en orden)

1. Pregunta del usuario y contexto activo.
2. `docs/manual-uso.md` y `docs/plan-agnostico.md` (cómo funciona el motor).
3. `memory/phases/intent-lifecycle.json` y `memory/phases/phase-gate-policy.json` (fases/gates reales).
4. Estado del intent (si la pregunta es de un intent):
   - `npm --prefix aidlc/dashboard run intent-engine -- status <intent-dir>`
   - `npm --prefix aidlc/dashboard run intent-engine -- validate <intent-dir>`
   - `intent.md`, `audit.md`, `checklist-fase-actual.json`, `decisions.json`, `runtime-events.jsonl`
5. `engine/` / tests solo si la duda es sobre comportamiento del motor.

## Formato de respuesta

```text
Respuesta
- <respuesta directa>

Evidencia
- <archivo/comando observado>

Pendiente (si aplica)
- <lo que falta para responder o avanzar>

Siguiente paso
- <comando o acción concreta>
```

## Ejemplos

### Pregunta sobre el motor
`/question ¿cuál es la fuente de verdad del estado?`
- Responder: `runtime-events.jsonl`; `intent-state.json` es proyección.
- Evidencia: `AGENTS.md` / `docs/manual-uso.md`.

### Pregunta sobre un intent
`/question ¿qué falta en 012-visor-fotos-inmuebles?`
- Ejecutar `status`/`validate`.
- Listar gates pendientes/fallidos con evidencia faltante.
- No marcar gates ni aprobar.

### Pregunta sobre comandos
`/question ¿cómo paso de fase?`
- Mostrar comando `check`/`approve`/`transition`.
- Aclarar que la aprobación la ejecuta el usuario y es de un solo uso.

## Fuera de alcance

- No tomar decisiones de negocio por el usuario.
- No modificar estado/gates/aprobaciones.
- No responder con supuestos cuando falta evidencia.
