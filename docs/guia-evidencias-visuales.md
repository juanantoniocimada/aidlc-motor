# Guía de evidencias visuales (AIDLC Motor)

Convención determinista para evidencias de fases con entregable verificable.

## Cuándo es obligatoria

Según `memory/phases/phase-gate-policy.json` (fuente única):

- **Obligatoria (gate bloqueante)**: `CONSTRUCTION`, `TECHNICAL_REVIEW`, `BUSINESS_VALIDATION`.
- **No bloqueante por política**: `DISCOVERY`, `INTENT`, `SPECIFICATION`, `DESIGN`, `OUTCOME_REVIEW` (se puede adjuntar si aporta valor).

Si una fase bloqueante no puede tener evidencia visual real, registrar una excepción trazable en `visual-evidence.json`:

```json
{
  "exception": {
    "justification": "Motivo verificable y concreto...",
    "approvedBy": "usuario",
    "phase": "CONSTRUCTION"
  },
  "criteria": []
}
```

## Convención de carpeta

Dentro del intent:

```text
<intent>/
  visual-evidence.json          # manifiesto (schema: memory/schemas/visual-evidence.schema.json)
  visual-evidence/              # archivos referenciados (png/jpg/webp/mp4/webm)
```

- Los `evidence[]` del manifiesto deben apuntar a rutas dentro del intent (por ejemplo `visual-evidence/front-pending.png`).
- El motor valida que existan y que no escapen del directorio del intent.

## Reglas de captura (obligatorias)

- Capturar **solo la ventana/app/flujo relevante** (no escritorio completo).
- El vídeo debe mostrar el **resultado real** del intent/fase (no escritorio estático).
- Para UI web: preferir **captura headless** (Chrome/Puppeteer/Playwright). No usar `screencapture` de escritorio completo.
- Para Adminer/servicios con login: automatizar login + captura headless (no dejar credenciales en evidencia ni en código).
- Antes de capturar una nueva ronda, **limpiar evidencias antiguas reemplazadas** de la misma fase para evitar mezcla.
- Nombrado auditable por criterio/flujo: `front-pending.png`, `front-done.png`, `adminer-tasks.png`, `e2e-real.mp4`.

## Comando reproducible (UI web, headless con Puppeteer)

Ejemplo genérico (ajustar URL/selectores al proyecto; no hardcodear secretos):

```sh
# desde la carpeta del intent
mkdir -p visual-evidence

node --input-type=module -e '
import puppeteer from "puppeteer";
const browser = await puppeteer.launch({ headless: "new" });
const page = await browser.newPage();
await page.setViewport({ width: 1280, height: 720 });
await page.goto(process.env.APP_URL ?? "http://localhost:3000", { waitUntil: "networkidle2" });
await page.screenshot({ path: "visual-evidence/front-pending.png" });
// ... ejecutar acción real del flujo ...
await page.screenshot({ path: "visual-evidence/front-done.png" });
await browser.close();
'
```

Para Adminer/login (ejemplo de patrón; credenciales por env):

```sh
ADMINER_URL=http://localhost:8080 ADMINER_USER=... ADMINER_PASS=... node --input-type=module -e '
import puppeteer from "puppeteer";
const browser = await puppeteer.launch({ headless: "new" });
const page = await browser.newPage();
await page.goto(process.env.ADMINER_URL, { waitUntil: "networkidle2" });
await page.type("input[name=auth\\[username\\]]", process.env.ADMINER_USER);
await page.type("input[name=auth\\[password\\]]", process.env.ADMINER_PASS);
await page.click("input[type=submit]");
await page.waitForNavigation({ waitUntil: "networkidle2" });
await page.screenshot({ path: "visual-evidence/adminer-tasks.png" });
await browser.close();
'
```

## Vídeo E2E corto (resultado real)

Grabar la secuencia real (inicial -> acción -> pending -> done -> BD/Adminer). Ejemplo con Playwright (si está instalado en el proyecto destino):

```sh
# Ejemplo orientativo: grabación con Playwright
npx playwright codegen --target=javascript -o /tmp/e2e-flow.mjs "$APP_URL"
# o script propio que guarda video en visual-evidence/e2e-real.webm/mp4
```

También válido: `ffmpeg` para montar una secuencia corta desde capturas headless reales del flujo (no escritorio estático):

```sh
ffmpeg -y -framerate 2 -i visual-evidence/step-%02d.png -pix_fmt yuv420p visual-evidence/e2e-real.mp4
```

## Limpieza de evidencias antiguas

Antes de reemplazar evidencias de una fase:

```sh
# revisar qué se va a borrar
ls -la visual-evidence/
# borrar solo evidencias obsoletas de la fase (ejemplo)
rm -f visual-evidence/front-old-*.png visual-evidence/e2e-old.mp4
```

Mantener solo las evidencias referenciadas por `visual-evidence.json`.

## Checklist mínimo por evidencia

- [ ] Captura solo ventana/app/flujo relevante.
- [ ] Vídeo muestra resultado real (pending -> done / estado final).
- [ ] Nombres auditables (`front-pending`, `front-done`, `adminer-tasks`, `e2e-real.mp4`).
- [ ] `visual-evidence.json` referencia los archivos existentes.
- [ ] Sin secretos en capturas ni en comandos versionados.
