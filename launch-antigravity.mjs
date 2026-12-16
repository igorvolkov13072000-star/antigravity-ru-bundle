import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { execFileSync, spawn } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { readDevToolsPort, resolveActiveChannels } from './src/paths.mjs';
import { readDaemonPid } from './src/service.mjs';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const NODE_EXE = process.execPath;
const CLI_MJS = path.join(__dirname, 'cli.mjs');
const LOCK_FILE = path.join(os.tmpdir(), 'antigravity-ondemand-launcher.pid');

function resolveAntigravityExe() {
  try {
    const ch = resolveActiveChannels('stable');
    if (ch[0]?.exePath && fs.existsSync(ch[0].exePath)) return ch[0].exePath;
  } catch {}
  const localAppData = process.env.LOCALAPPDATA || path.join(os.homedir(), 'AppData', 'Local');
  return path.join(localAppData, 'Programs', 'antigravity', 'Antigravity.exe');
}

const ANTIGRAVITY_EXE = resolveAntigravityExe();

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

function isPidAlive(pid) {
  if (!Number.isInteger(pid) || pid <= 0) return false;
  try {
    process.kill(pid, 0);
    return true;
  } catch {
    return false;
  }
}

function readExistingMonitorPid() {
  try {
    if (!fs.existsSync(LOCK_FILE)) return 0;
    const pid = Number.parseInt(fs.readFileSync(LOCK_FILE, 'utf8').trim(), 10);
    if (pid > 0 && pid !== process.pid && isPidAlive(pid)) return pid;
  } catch {}
  return 0;
}

function writeMonitorLock() {
  try {
    fs.writeFileSync(LOCK_FILE, String(process.pid), 'utf8');
  } catch {}
}

function removeMonitorLock() {
  try {
    if (fs.existsSync(LOCK_FILE)) {
      const cur = Number.parseInt(fs.readFileSync(LOCK_FILE, 'utf8').trim(), 10);
      if (cur === process.pid) fs.unlinkSync(LOCK_FILE);
    }
  } catch {}
}

function ensureDaemonStarted() {
  if (readDaemonPid() > 0) return;
  try {
    execFileSync(NODE_EXE, [CLI_MJS, 'start', '--no-autostart'], {
      windowsHide: true,
      stdio: 'ignore',
      timeout: 15000
    });
  } catch {}
}

function stopDaemon() {
  try {
    execFileSync(NODE_EXE, [CLI_MJS, 'stop'], {
      windowsHide: true,
      stdio: 'ignore',
      timeout: 15000
    });
  } catch {}
}

function stopAdbServer() {
  try {
    execFileSync('taskkill', ['/IM', 'adb.exe', '/F'], {
      windowsHide: true,
      stdio: 'ignore',
      timeout: 5000
    });
  } catch {}
}

function launchAntigravityApp(extraArgs) {
  const hasCdp = extraArgs.some((a) => /^--remote-debugging-port(?:=|$)/i.test(a));
  const finalArgs = hasCdp ? extraArgs : ['--remote-debugging-port=0', ...extraArgs];
  const child = spawn(ANTIGRAVITY_EXE, finalArgs, {
    cwd: path.dirname(ANTIGRAVITY_EXE),
    detached: true,
    stdio: 'ignore',
    windowsHide: false
  });
  child.unref();
}

async function isAntigravityPortAlive() {
  try {
    const channels = resolveActiveChannels('stable');
    const portFile = channels[0]?.portFile;
    const port = portFile ? readDevToolsPort(portFile) : 0;
    if (!port) return false;
    const res = await fetch(`http://127.0.0.1:${port}/json/version`, {
      signal: AbortSignal.timeout(1200)
    });
    return res.ok;
  } catch {
    return false;
  }
}

function isAntigravityProcessAlive() {
  try {
    const out = execFileSync('tasklist', ['/FI', 'IMAGENAME eq Antigravity.exe', '/FO', 'CSV', '/NH'], {
      windowsHide: true,
      encoding: 'utf8',
      timeout: 3000
    });
    return /"Antigravity\.exe"/i.test(out);
  } catch {
    return false;
  }
}

async function main() {
  const extraArgs = process.argv.slice(2);
  const existingMonitor = readExistingMonitorPid();

  ensureDaemonStarted();
  launchAntigravityApp(extraArgs);

  if (existingMonitor > 0) {
    return;
  }

  writeMonitorLock();
  process.on('exit', removeMonitorLock);
  process.on('SIGINT', () => { removeMonitorLock(); process.exit(0); });
  process.on('SIGTERM', () => { removeMonitorLock(); process.exit(0); });

  await sleep(8000);

  while (true) {
    const portAlive = await isAntigravityPortAlive();
    if (portAlive) {
      await sleep(4000);
      continue;
    }

    if (isAntigravityProcessAlive()) {
      await sleep(4000);
      continue;
    }

    await sleep(3000);
    if (isAntigravityProcessAlive()) {
      continue;
    }

    stopDaemon();
    stopAdbServer();
    removeMonitorLock();
    break;
  }
}

main().catch(() => {
  removeMonitorLock();
  process.exit(1);
});
