const { contextBridge, ipcRenderer } = require("electron");

contextBridge.exposeInMainWorld("coldTweaks", Object.freeze({
  runAction(actionName) {
    return ipcRenderer.invoke("cold-tweaks:run-action", actionName);
  },
  getBenchmarkComparison() {
    return ipcRenderer.invoke("cold-tweaks:get-benchmark");
  },
  platform: "desktop"
}));
