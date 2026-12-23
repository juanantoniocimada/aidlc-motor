# Manual de uso — AIDLC Motor

## 1) Qué es

AIDLC Motor es un marco de trabajo por **intents**: cada cambio relevante se gestiona como un intent con fases, gates, evidencia, audit y trazabilidad.

- **Fuente de verdad:** `runtime-events.jsonl`
- **Proyección reconstruible:** `intent-state.json` (no editar a mano)
- **Dashboard:** solo lectura

## 2) Conceptos

- **Intent**: unidad de trabajo (problema/objetivo) con carpeta propia.
- **Fase**: etapa del ciclo (p. ej. DISCOVERY → INTENT → SPECIFICATION → ... → OUTCOME_REVIEW, según catálogo activo).
- **Gate**: condición verificable para avanzar.
- **Aprobación**: confirmación explícita del usuario; no la simula el agente.
- **Audit**: registro legible de decisiones, mensajes, transiciones y hallazgos.

## 3) Estructura mínima en un proyecto

```text
<proyecto>/
  AGENTS.md
  architecture-inception/aidlc/
    engine/
    dashboard/
    spaces/default/
      memory/
        README.md
        project-profile.md
        phases/intent-lifecycle.json
        phases/phase-gate-policy.json
        phases/construction.md
        schemas/*
      intents/
        <NNN-slug>/
          intent.md
          audit.md
          runtime-events.jsonl
          intent-state.json
          checklist-fase-actual.json
```

## 4) Comandos principales

Ejecutar desde la raíz AI-DLC del proyecto (donde aplique).

> Convención por defecto: espacio `default` (`spaces/default/...`). Si el proyecto usa otro espacio, sustituye `<space>`/la ruta por la detectada en onboarding.

```sh
# Estado / validación
npm --prefix aidlc/dashboard run intent-engine -- status aidlc/spaces/default/intents/<INTENT>
npm --prefix aidlc/dashboard run intent-engine -- validate aidlc/spaces/default/intents/<INTENT>

# Inicializar / adoptar
npm --prefix aidlc/dashboard run intent-engine -- init aidlc/spaces/default/intents/<INTENT>
npm --prefix aidlc/dashboard run intent-engine -- adopt aidlc/spaces/default/intents/<INTENT> --phase <FASE>

# Gates / transición (la aprobación la ejecuta el usuario)
npm --prefix aidlc/dashboard run intent-engine -- check aidlc/spaces/default/intents/<INTENT> <gate> --status PASS --actor usuario --evidence file:audit.md
npm --prefix aidlc/dashboard run intent-engine -- approve aidlc/spaces/default/intents/<INTENT> --action phase-transition --target <FASE> --actor usuario
npm --prefix aidlc/dashboard run intent-engine -- transition aidlc/spaces/default/intents/<INTENT> --to <FASE> --approval <approval-id>

# Mensajes / decisiones
npm --prefix aidlc/dashboard run intent-engine -- record-message aidlc/spaces/default/intents/<INTENT> --actor user --text "..."
npm --prefix aidlc/dashboard run intent-engine -- decision aidlc/spaces/default/intents/<INTENT> add --id DEC-001 --question "..." --requires-user true --source "intent.md#..." --actor assistant
npm --prefix aidlc/dashboard run intent-engine -- decision aidlc/spaces/default/intents/<INTENT> resolve --id DEC-001 --resolution "..." --actor user
```

> Los IDs reales de fase/gate salen de `memory/phases/intent-lifecycle.json` y `phase-gate-policy.json`. No los supongas.

## 5) Comandos de interacción (prompts)

### `/onboarding`
Analiza el workspace y prepara el motor para ese proyecto.
- Inspección de solo lectura.
- Genera perfil de proyecto y estructura AI-DLC mínima.
- No inventa negocio; marca lo desconocido como `PENDIENTE`.
- Ver spec: `prompts/onboarding.md`.

### `/intent`
Crea o continúa un intent siguiendo el ciclo AI-DLC.
- Redacta a partir del chat/evidencia.
- No aprueba transiciones por el usuario.
- Ver spec: `prompts/intent-motor-prompt.md`.

### `/question`
Responde preguntas sobre el motor o el estado de intents.
- Responde con evidencia (archivos, comandos, estado real).
- No ejecuta cambios destructivos.
- Ver spec: `prompts/question.md`.

## 6) Dashboard

```sh
# desde architecture-inception/
npm --prefix aidlc/dashboard install
npm --prefix aidlc/dashboard run start
```

El dashboard es de **solo lectura**. Regenera índices con:

```sh
npm --prefix aidlc/dashboard run intents
npm --prefix aidlc/dashboard run mapa
```

## 7) Reglas operativas

- No inventar requisitos, eventos ni métricas.
- Separar: **confirmado por usuario / observado en código / pendiente**.
- No saltar fases ni marcar gates sin evidencia.
- **Evidencia gráfica y de vídeo obligatoria antes de pasar de fase**: cada fase debe dejar evidencia visual/vídeo registrada (`visual-evidence.json`) antes de su transición.
- No aprobar en nombre del usuario.
- Documentar acuerdos y avances en `audit.md`.
- Tras cambiar el motor: `validate` y `node --test aidlc/engine/engine.test.mjs`.

## 8) Modo seguro ante dudas

Si falta contexto del proyecto: crear estructura mínima, registrar lo observado, dejar pendiente lo desconocido y preguntar solo la decisión que desbloquea el siguiente paso.
