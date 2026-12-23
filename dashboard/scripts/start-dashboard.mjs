import { spawn } from 'node:child_process';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { mkdtemp, writeFile, rm } from 'node:fs/promises';
import os from 'node:os';
import { startExecutionServer } from './execution-server.mjs';
import { existsSync } from 'node:fs';


const dashboardDirectory = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const spaceName = process.env.AIDLC_SPACE ?? 'default';
const embeddedSpace = path.resolve(dashboardDirectory, `../spaces/${spaceName}`);
const standaloneSpace = path.resolve(dashboardDirectory, '../templates/space');
const spaceDirectory = existsSync(path.join(embeddedSpace, 'memory/phases/intent-lifecycle.json')) ? embeddedSpace
  : existsSync(path.join(standaloneSpace, 'memory/phases/intent-lifecycle.json')) ? standaloneSpace
  : (process.env.AIDLC_SPACE_ROOT ? path.resolve(process.env.AIDLC_SPACE_ROOT) : embeddedSpace);
const observationServer = await startExecutionServer(path.resolve(spaceDirectory, 'telemetry'));
const proxyDirectory = await mkdtemp(path.join(os.tmpdir(), 'aidlc-proxy-'));
const proxyFile = path.join(proxyDirectory, 'proxy.json');
const proxyConfig = {
  '/api/engine-execution': { target: 'http://127.0.0.1:' + observationServer.port, secure: false, timeout: 0 },
};
// Integración externa opcional (desactivada por defecto; no asume backend de proyecto).
if (process.env.AIDLC_EXTERNAL_API_URL) {
  const target = process.env.AIDLC_EXTERNAL_API_URL;
  proxyConfig['/api/users'] = { target, secure: false, pathRewrite: { '^/api': '' } };
  proxyConfig['/api/intents'] = { target, secure: false, pathRewrite: { '^/api': '' } };
}
await writeFile(proxyFile, JSON.stringify(proxyConfig, null, 2));
const children = [
  spawn(process.execPath, ['scripts/watch-intents.mjs'], {
    cwd: dashboardDirectory,
    stdio: 'inherit',
  }),
  // Los datos públicos cambian con cada observación. El polling de la aplicación
  // los refresca sin que Vite recargue la página y cierre el detalle del intent.
  spawn(process.execPath, ['node_modules/@angular/cli/bin/ng.js', 'serve', '--host', '127.0.0.1', '--port', String(process.env.PORT || 4301), '--live-reload=false', '--hmr=false', '--proxy-config', proxyFile], {
    cwd: dashboardDirectory,
    stdio: 'inherit',
  }),
];
let stopping = false;

const stopChildren = (signal = 'SIGTERM') => {
  if (stopping) return;
  stopping = true;
  void observationServer.close();
  void rm(proxyDirectory, { recursive: true, force: true });
  for (const child of children) {
    if (child.exitCode === null && !child.killed) child.kill(signal);
  }
};

for (const child of children) {
  child.on('error', (error) => {
    console.error('No se pudo iniciar un proceso del dashboard:', error);
    stopChildren();
  });
  child.on('exit', (code) => {
    if (!stopping && code !== 0) {
      console.error(`Un proceso del dashboard terminó con código ${code}.`);
      stopChildren();
    }
  });
}

process.on('SIGINT', () => stopChildren('SIGINT'));
process.on('SIGTERM', () => stopChildren('SIGTERM'));
