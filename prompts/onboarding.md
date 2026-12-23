# Comando `/onboarding` — AIDLC Motor

## Propósito

Preparar un proyecto nuevo (o existente) para usar el motor AI-DLC de forma agnóstica, analizando el workspace real y generando la base mínima sin inventar negocio.

## Cuándo usarlo

- El usuario dice `/onboarding`, "prepara AI-DLC en este repo", "analiza mi proyecto para usar el motor".
- También cuando se detecta un repo sin estructura AI-DLC y el usuario quiere empezar.

## Principios

- **Solo lectura primero**: inspeccionar antes de crear.
- **No destructivo**: no borrar ni sobrescribir contenido existente sin confirmación.
- **No inventar**: lo desconocido queda `PENDIENTE`.
- **Separar**: `confirmado por usuario` / `observado` / `pendiente`.
- **Idempotente**: si ya existe, detectar y proponer completar/actualizar, no duplicar.

## Flujo

### 1) Inspección del workspace (observado)

Recopilar evidencia (rutas reales):

- Raíz del repo, si es git, estructura de carpetas.
- Archivos de contexto: `README*`, `AGENTS*`, `CONTRIBUTING*`, docs, ADRs.
- Stack y manifiestos: `package.json`, `pnpm-workspace`, `pyproject.toml`, `go.mod`, `Cargo.toml`, `pom.xml`, `build.gradle`, `composer.json`, etc.
- Componentes/servicios: apps, APIs, DB, infra, scripts.
- Comandos reales: test/build/lint/dev (solo los observados en manifests/scripts/Makefile/CI).
- CI/CD: `.github/workflows`, pipelines, docker/compose.
- AI-DLC existente: `architecture-inception/aidlc/`, intents previos.

Salida de esta fase: mapa observado (breve, con rutas).

### 2) Clasificación

Producir un perfil con tres bloques:

- **Confirmado por usuario**: solo lo que el usuario haya dicho explícitamente.
- **Observado**: hechos verificables en archivos/comandos.
- **Pendiente**: decisiones/áreas que no se pueden inferir.

No inferir dominio de negocio más allá de lo observable. No asignar nombres funcionales sin evidencia.

### 3) Artefactos a generar (mínimo)

Crear solo lo que falta:

```text
AGENTS.md (o propuesta de sección si ya existe)
architecture-inception/aidlc/
  spaces/default/
    memory/
      README.md
      project-profile.md
      phases/intent-lifecycle.json
      phases/phase-gate-policy.json
      phases/construction.md
      schemas/* (si aplica)
    intents/
      .gitkeep
```

Si el proyecto ya tiene motor/dashboard en otra ruta, respetar la ruta existente y registrar la decisión.

### 4) `project-profile.md` (plantilla de salida)

```md
# Perfil de proyecto (AI-DLC)

## Confirmado por el usuario
- ...

## Observado
- Repo/ruta: ...
- Stack: ...
- Componentes:
  - `<ruta>` — <tipo> — test:`...` build:`...` run:`...`
- Comandos de validación observados: ...
- CI/CD observado: ...
- Estructura AI-DLC existente: ...

## Pendiente / preguntas mínimas
- ¿Cuál es el objetivo de negocio de este proyecto? (si no está en README)
- ¿Qué componente es crítico?
- ¿Hay restricciones de seguridad/datos/despliegue?

## Reglas locales para el motor
- Ejecutar comandos desde la carpeta del componente afectado.
- No inventar requisitos ni evidencia.
- (añadir solo reglas observadas/confirmadas)
```

### 5) Resultado al usuario

Responder con:

1. Qué se observó (resumen corto + rutas).
2. Qué se creó / qué faltó crear.
3. Pendientes mínimos (máx. 3 preguntas, solo si bloquean).
4. Siguiente paso sugerido: `/intent` para crear el primer intent o `status/validate` si ya había intents.

## Comprobaciones

- No se sobrescribieron archivos existentes.
- No se copiaron datos de otro proyecto.
- El perfil separa confirmado/observado/pendiente.
- La estructura creada es mínima y válida.

## Ejemplo de invocación

```text
/onboarding
```

Opcional con contexto:

```text
/onboarding Este repo es un monorepo; quiero usar AI-DLC para cambios de backend y frontend.
```
