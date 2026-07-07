const { app, BrowserWindow, dialog, ipcMain, shell } = require("electron");
const { spawn } = require("node:child_process");
const fs = require("node:fs");
const path = require("node:path");

let mainWindow;
let runtimePaths;

const actions = {
  "apply-safe": { file: "1 Apply Safe Windows Gaming Tweaks.bat", admin: true },
  "install-config": { file: "2 Install Fortnite Optimized Config.bat", admin: false },
  "verify": { file: "6 Verify Tweaks Installed.bat", admin: false },
  "aim-input": { file: "10 Apply Aim Input Optimizer.bat", admin: true },
  "audit": { file: "7 Audit Processes For Gaming.bat", admin: false },
  "freeze-diagnosis": { file: "21 Diagnose Freeze Session.bat", admin: false },
  "ai-optimizer": { file: "12 Start AI Gaming Optimizer.bat", admin: true, gameMode: true },
  "restore-session": { file: "20 Emergency Smoothness Recovery.bat", admin: true },
  "network-restore": { file: "14 Restore Network Defaults.bat", admin: true },
  "danger-scan": { file: "15 Danger Scan.bat", admin: false },
  "danger-clean": { file: "16 Clean Dangerous Tweaks.bat", admin: true },
  "revert-safe": { file: "3 Revert Safe Windows Gaming Tweaks.bat", admin: true },
  "benchmark-baseline": { file: "17 Capture Baseline Benchmark.bat", admin: true, gameMode: true },
  "benchmark-optimized": { file: "18 Capture Optimized Benchmark.bat", admin: true, gameMode: true },
  "benchmark-compare": { file: "19 Compare Fortnite Benchmarks.bat", admin: false }
};

function copyRuntimeFiles(source, destination) {
  fs.mkdirSync(destination, { recursive: true });
  fs.cpSync(source, destination, { recursive: true, force: true });
}

function resolveRuntimePaths() {
  if (runtimePaths) return runtimePaths;

  if (app.isPackaged) {
    const runtimeRoot = path.join(app.getPath("userData"), "runtime");
    const safeDir = path.join(runtimeRoot, "safe-tweaks");
    const configDir = path.join(runtimeRoot, "11 Fortnite Optimization");

    copyRuntimeFiles(path.join(process.resourcesPath, "safe-tweaks"), safeDir);
    copyRuntimeFiles(path.join(process.resourcesPath, "11 Fortnite Optimization"), configDir);

    runtimePaths = {
      webDir: path.join(process.resourcesPath, "control-center"),
      safeDir
    };
  } else {
    runtimePaths = {
      webDir: path.resolve(__dirname, ".."),
      safeDir: path.resolve(__dirname, "..", "..", "_Recommended Safe Tweaks")
    };
  }

  return runtimePaths;
}

function launchAdminBatch(file) {
  const escaped = file.replace(/'/g, "''");
  const command = [
    "$file = '" + escaped + "'",
    "Start-Process -FilePath $env:ComSpec -ArgumentList @('/d','/c',([char]34 + $file + [char]34)) -Verb RunAs"
  ].join("; ");
  const encoded = Buffer.from(command, "utf16le").toString("base64");
  const child = spawn("powershell.exe", ["-NoProfile", "-EncodedCommand", encoded], {
    detached: true,
    stdio: "ignore",
    windowsHide: true
  });
  child.unref();
}

function launchRegularBatch(file) {
  const child = spawn("cmd.exe", ["/d", "/c", '"' + file + '"'], {
    detached: true,
    stdio: "ignore",
    windowsHide: false
  });
  child.unref();
}

function readBenchmarkComparison() {
  const { safeDir } = resolveRuntimePaths();
  const comparisonPath = path.join(safeDir, "Reports", "Benchmarks", "comparison-latest.json");

  if (!fs.existsSync(comparisonPath)) {
    return { available: false, message: "Capture baseline and optimized runs, then compare them." };
  }

  try {
    const text = fs.readFileSync(comparisonPath, "utf8").replace(/^\uFEFF/, "");
    return { available: true, data: JSON.parse(text) };
  } catch (error) {
    return { available: false, message: "Could not read benchmark results: " + error.message };
  }
}

ipcMain.handle("cold-tweaks:run-action", async (_event, actionName) => {
  if (typeof actionName !== "string" || !Object.prototype.hasOwnProperty.call(actions, actionName)) {
    return { ok: false, message: "Unknown action." };
  }

  const entry = actions[actionName];
  const { safeDir } = resolveRuntimePaths();
  const file = path.join(safeDir, entry.file);

  if (!fs.existsSync(file)) {
    return { ok: false, message: "Required script is missing: " + entry.file };
  }

  try {
    if (entry.admin) {
      launchAdminBatch(file);
    } else {
      launchRegularBatch(file);
    }

    if (entry.gameMode && mainWindow) {
      setTimeout(() => {
        if (mainWindow && !mainWindow.isDestroyed()) mainWindow.minimize();
      }, 900);
    }

    return { ok: true, message: "Launched " + actionName };
  } catch (error) {
    return { ok: false, message: error.message };
  }
});

ipcMain.handle("cold-tweaks:get-benchmark", () => readBenchmarkComparison());

async function createWindow() {
  const { webDir } = resolveRuntimePaths();

  mainWindow = new BrowserWindow({
    width: 1500,
    height: 940,
    minWidth: 1080,
    minHeight: 720,
    backgroundColor: "#07040a",
    autoHideMenuBar: true,
    show: false,
    webPreferences: {
      preload: path.join(__dirname, "preload.cjs"),
      contextIsolation: true,
      nodeIntegration: false,
      sandbox: true,
      backgroundThrottling: true
    }
  });

  mainWindow.webContents.setWindowOpenHandler(({ url }) => {
    if (/^https?:/i.test(url)) {
      shell.openExternal(url);
    }
    return { action: "deny" };
  });

  mainWindow.once("ready-to-show", () => mainWindow.show());
  mainWindow.on("closed", () => {
    mainWindow = null;
  });

  await mainWindow.loadFile(path.join(webDir, "index.html"));
}

async function runSmokeTest() {
  await app.whenReady();
  const { webDir, safeDir } = resolveRuntimePaths();
  const missing = [];

  for (const entry of Object.values(actions)) {
    const scriptPath = path.join(safeDir, entry.file);
    if (!fs.existsSync(scriptPath)) missing.push(scriptPath);
  }

  for (const file of ["index.html", "styles.css", "app.js", path.join("assets", "infinite-tsukuyomi-naruto.3840x2160.mp4")]) {
    const assetPath = path.join(webDir, file);
    if (!fs.existsSync(assetPath)) missing.push(assetPath);
  }

  const configPath = path.join(path.dirname(safeDir), "11 Fortnite Optimization", "GameUserSettings_Optimized_2026.ini");
  if (!fs.existsSync(configPath)) missing.push(configPath);

  if (missing.length > 0) {
    throw new Error("Packaged resources are missing:\n" + missing.join("\n"));
  }

  console.log(JSON.stringify({
    ok: true,
    actions: Object.keys(actions).length,
    webDir,
    safeDir,
    benchmarkAvailable: fs.existsSync("C:\\Program Files\\NVIDIA Corporation\\FrameViewSDK\\bin\\PresentMon_x64.exe")
  }));
  app.quit();
}

if (process.argv.includes("--smoke-test")) {
  runSmokeTest().catch((error) => {
    console.error(error.stack || error.message);
    app.exit(1);
  });
} else {
  const singleInstance = app.requestSingleInstanceLock();
  if (!singleInstance) {
    app.quit();
  } else {
    app.on("second-instance", () => {
      if (mainWindow) {
        if (mainWindow.isMinimized()) mainWindow.restore();
        mainWindow.focus();
      }
    });

    app.whenReady().then(createWindow).catch((error) => {
      dialog.showErrorBox("Cold Tweaks could not start", error.message);
      app.quit();
    });

    app.on("window-all-closed", () => app.quit());
  }
}



