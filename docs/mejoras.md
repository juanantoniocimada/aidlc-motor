# Mejoras detectadas (AIDLC Motor)

## Evidencias visuales (dashboard/motor)
- La captura usada para evidencia no debe ser pantalla completa del escritorio; debe capturar solo la ventana/app/flujo relevante.
- El vídeo debe mostrar el resultado real del intent/fase (no solo escritorio estático).
- El dashboard/generador espera la carpeta `visual-evidence/` dentro del intent; documentar claramente la convención (`visual-evidence/` + `visual-evidence.json`).
- Añadir comando/guía para generar evidencia (captura ventana + vídeo corto) de forma reproducible.

## Observado en uso
- 2026-12-26: al generar evidencias con `screencapture -x` se capturó el escritorio completo; conviene usar captura de ventana/navegador.

## Regla de evidencias por fase
- Revisar si es realmente necesario exigir evidencia gráfica y vídeo en **cada fase** (puede ser excesivo en fases de planning/setup).
- Propuesta: exigir evidencia solo en fases con entregable verificable (p. ej. CONSTRUCTION/BUSINESS_VALIDATION) o permitir excepción justificada.

## Onboarding
- En `/onboarding` preguntar obligatoriamente por cuenta/usuario de GitHub (o proveedor Git) del desarrollador/proyecto, y si se usarán repos nuevos o existentes.

## Backlog / SPECIFICATION
- Exigir en intents de esqueleto/integración una HU explícita de **smoke test end-to-end** que pruebe la cadena completa (front -> API -> BD/cola -> worker -> resultado), no solo healthchecks por componente.
- En revisión de backlog, validar que existe al menos una HU de “conexión completa” cuando el sistema tenga múltiples servicios.
- Para capturas de UI web, usar captura headless del navegador (ej. Chrome headless/Puppeteer) en vez de screenshot de escritorio completo.
- Para Adminer/servicios con login, automatizar login+captura headless para evitar capturas con escritorio/opencode.
- Limpiar evidencias antiguas de la misma fase cuando se reemplacen (evitar mezclar dashboard + producto).
- Para vídeo E2E: automatizar el flujo con navegador headless (Puppeteer/Chrome) y capturar secuencia real de estados (inicial -> acción -> pending -> done -> BD/Adminer), luego montar vídeo.
- Incluir en la evidencia E2E: estado `pending` (creado por API), estado `done` + `processed_by=worker` (actualizado por worker), vista en front y fila en BD/Adminer; opcional pero recomendable: captura de logs del worker.
- No usar `screencapture` de escritorio para UI web; en macOS captura el escritorio completo y puede incluir ventanas ajenas. Si se usa, limitar a ventana concreta y verificar el contenido.
- Al reemplazar evidencias, borrar las antiguas de la fase para evitar mezcla de capturas irrelevantes.
- Nombrar evidencias por criterio/flujo (`front-pending`, `front-done`, `adminer-tasks`, `e2e-real.mp4`) para que sean auditables.

## Fases / transición (NOTA PARA MEJORA)
- No se puede suponer la siguiente fase. Los nombres de fases deben estar **determinados programáticamente** por el motor/catálogo (fuente única).
- El motor **no debe sugerir** el cambio de fase; debe **preguntar explícitamente** si se pasa de fase o no, y solo aceptar fases válidas del catálogo.
- Confusión detectada: tras CONSTRUCTION se intentó usar `QUALITY_REVIEW`, pero el catálogo real usa `TECHNICAL_REVIEW`. Esto debe quedar bloqueado/validado por el motor con mensaje claro (fase inválida + fases válidas).

## Backlog / determinismo (NOTA PARA MEJORA)
- Estados de backlog inconsistentes en uso (`HECHA` vs `COMPLETADA`): el schema acepta `PENDIENTE | EN CURSO | BLOQUEADA | HECHA` (determinista).
- No se puede suponer ni “normalizar” libremente. Debe estar **programáticamente anotado/validado**: valores permitidos en fuente única (schema), error accionable cuando no coincide, y prompts/skill alineados al mismo catálogo.

## Revisión técnica / riesgos (NOTA PARA MEJORA)
- Debe ser **determinista**: si se genera/detecta un riesgo, debe aparecer registrado (p. ej. en `risk-register.json`) y ser visible en dashboard/artefactos; no puede quedar solo en chat.
- Igual con código: si se detecta un hallazgo de código, debe aparecer registrado (p. ej. en `quality-review.json`) con evidencia trazable.
- El motor/proceso debe exigirlo programáticamente (gate/check): sin registro válido no avanza la fase.
- Sin suposiciones ni normalización libre; fuente única de schema/formato.
- La revisión debe cubrir al menos: duplicación, deuda de esquema/migraciones, manejo de errores/reintentos, secretos/config hardcodeada, seguridad mínima, tests/CI y observabilidad.
- `quality-review.json` debe usar estados deterministas compatibles con dashboard/CSS (`OK|ATENCION|ALTA` o los definidos por schema) para que cada hallazgo muestre color; evitar variantes libres (`HIGH`, `ATTENTION`, etc.).

## 2026-12-26 — Fricción en transiciones de fase
- Problema observado: pasar de fase requiere 2 comandos (approve en terminal interactivo + transition con approvalId) y el usuario debe copiar/pegar IDs. Genera mucha fricción.
- Mejora propuesta: comando único `next`/`advance` que, si gates están en PASS, pida confirmación interactiva y ejecute approve+transition en un solo paso; o modo `--yes` en terminal interactivo. Alternativa: `approve --transition` atómico.
- Impacto: reduce errores de copiado y acelera operación sin perder trazabilidad (el evento se registra igual).

## 2026-12-27 — Intents quedaban abiertos (sin cerrar)

- Observado: 004/005/006 quedaron en CONSTRUCTION mientras se iniciaban siguientes intents.
- Causas:
  - Se priorizó velocidad ("next") sobre cierre.
  - Cerrar requiere muchas transiciones/aprobaciones manuales (fricción alta).
  - No hay aviso/bloqueo fuerte al iniciar otro intent si el anterior no está COMPLETED.
  - El agente siguió el impulso del usuario en vez de forzar el cierre.
- Mejora propuesta:
  - Comando `intent-engine.mjs next` / `advance` que guíe y ejecute approve+transition en un paso (interactivo).
  - Warning visible al hacer `init` de un intent nuevo si hay otro intent abierto en el mismo espacio (mostrar cuál y en qué fase está).
  - Checklist de cierre rápido (resumen) antes de `complete`.
  - Métrica en dashboard: "intents abiertos sin cerrar" destacada.

## 2026-12-27 — Regla propuesta por usuario
- No se debe permitir iniciar/avanzar a otro intent si hay uno abierto, salvo que el usuario use una **frase explícita definida en el motor** (override consciente y trazable).
- El override debe quedar registrado en eventos/audit (quién, cuándo, frase, motivo).
