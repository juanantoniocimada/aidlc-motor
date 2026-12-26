# Comando `/onboarding` — AIDLC Motor

## Propósito

Preparar el proyecto/workspace donde está instalado el motor AI-DLC para usarlo de forma agnóstica, analizando ese workspace real y generando la base mínima sin inventar negocio.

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

Inspeccionar el **workspace actual donde se ejecuta/instala el motor** (no otro proyecto). Recopilar evidencia (rutas reales):

- Raíz del repo/workspace, si es git, estructura de carpetas.
- Archivos de contexto: `README*`, `AGENTS*`, `CONTRIBUTING*`, docs, ADRs.
- Stack y manifiestos: `package.json`, `pnpm-workspace`, `pyproject.toml`, `go.mod`, `Cargo.toml`, `pom.xml`, `build.gradle`, `composer.json`, etc.
- Componentes/servicios: apps, APIs, DB, infra, scripts.
- Comandos reales: test/build/lint/dev (solo los observados en manifests/scripts/Makefile/CI).
- CI/CD: `.github/workflows`, pipelines, docker/compose.
- Infra/despliegue: Dockerfiles, compose, IaC (Terraform/K8s/etc.), plataforma de despliegue, entornos, dominios, puertos/servicios (solo lo observado; no asumir proveedor).
- Tooling local: comprobar `git` y `gh` (GitHub CLI) instalados/disponibles (`git --version`, `gh --version`, `gh auth status` solo si no expone secretos); registrar resultado observado. `gh` es requerido para flujo con GitHub (PR/issues/release); los commits git no dependen de `gh`.
- AI-DLC existente: buscar `**/aidlc/spaces/*/memory/phases/intent-lifecycle.json`, `intents/`, `engine/`, `dashboard/` (detectar espacio/ruta real; no asumir `default`).

Salida de esta fase: mapa observado (breve, con rutas).

### 2) Clasificación

Producir un perfil con tres bloques:

- **Confirmado por usuario**: solo lo que el usuario haya dicho explícitamente.
- **Observado**: hechos verificables en archivos/comandos.
- **Pendiente**: decisiones/áreas que no se pueden inferir.

No inferir dominio de negocio más allá de lo observable. No asignar nombres funcionales sin evidencia.

### 2.1) Preguntas obligatorias (confirmación del usuario)

Antes de cerrar el onboarding, preguntar explícitamente (si no está ya confirmado):

- ¿Cuál es la **cuenta/usuario de GitHub** (u otro proveedor Git) del desarrollador o del proyecto?
- ¿Se usarán **repositorios nuevos o existentes**? Si existen, indicar cuáles (owner/repo o URL).

Registrar la respuesta en `project-profile.md` bajo **Confirmado por el usuario**. Si no responde, queda en **Pendiente** (bloqueante para intents que impliquen integración Git/PR).

### 3) Artefactos a generar (mínimo)

Crear solo lo que falta, **en la ruta AI-DLC detectada**. Si no existe ninguna, usar la ruta por defecto del proyecto (`architecture-inception/aidlc/` o la acordada) y el espacio `default`:

```text
AGENTS.md (o propuesta de sección si ya existe)
<aidlc-root>/
  spaces/<space>/              # espacio detectado; si no hay, "default"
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

Si el proyecto ya tiene motor/dashboard/espacio en otra ruta o con otro nombre, respetarlo y registrarlo en `project-profile.md` (no crear uno paralelo).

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
- ¿Cómo se despliega / dónde corre (local, VPS, cloud, PaaS, on-prem)? ¿hay entornos (dev/stage/prod)?
- ¿Hay restricciones de seguridad/datos/despliegue?
- Cuenta/usuario Git proveedor (GitHub/GitLab/etc.) y si se usarán repos nuevos o existentes: ...

## Reglas locales para el motor
- Ejecutar comandos desde la carpeta del componente afectado.
- No inventar requisitos ni evidencia.
- (añadir solo reglas observadas/confirmadas)
```

### 5) Resultado al usuario

Responder con:

1. Qué se observó (resumen corto + rutas).
2. Qué se creó / qué faltó crear.
3. Pendientes mínimos (solo los que bloquean; la cuenta Git/proveedor y repos nuevos/existentes es obligatoria).
4. Siguiente paso sugerido: `/intent` para crear el primer intent o `status/validate` si ya había intents.

## Comprobaciones

- No se sobrescribieron archivos existentes.
- No se copiaron datos de otro proyecto.
- El perfil separa confirmado/observado/pendiente.
- La estructura creada es mínima y válida.
- Tooling verificado: `git` y `gh` (GitHub CLI) comprobados; si falta `gh`, queda registrado como pendiente/prerrequisito para operaciones GitHub.

## Ejemplo de invocación

```text
/onboarding
```

Opcional con contexto:

```text
/onboarding Este repo es un monorepo; quiero usar AI-DLC para cambios de backend y frontend.
```
