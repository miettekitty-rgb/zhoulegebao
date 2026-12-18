const { app, BrowserWindow, Menu, session, shell, protocol } = require("electron");
const path = require("path");
const fs = require("fs");

app.setAppUserModelId("com.miette.xiaoxiaoshouji");

protocol.registerSchemesAsPrivileged([
  {
    scheme: "app",
    privileges: {
      standard: true,
      secure: true,
      supportFetchAPI: true,
      corsEnabled: true,
      stream: true,
      codeCache: true
    }
  }
]);

function mimeOf(filePath) {
  const ext = path.extname(filePath).toLowerCase();
  if (ext === ".html") return "text/html; charset=utf-8";
  if (ext === ".png") return "image/png";
  if (ext === ".ico") return "image/x-icon";
  if (ext === ".json") return "application/json; charset=utf-8";
  if (ext === ".js") return "text/javascript; charset=utf-8";
  return "application/octet-stream";
}

function registerAppProtocol() {
  protocol.handle("app", (request) => {
    try {
      const url = new URL(request.url);
      let name = decodeURIComponent(url.pathname || "/").replace(/^\/+/, "") || "index.html";
      const filePath = path.join(__dirname, name);
      if (filePath !== __dirname && !filePath.startsWith(__dirname + path.sep)) {
        return new Response("Not found", { status: 404 });
      }
      const data = fs.readFileSync(filePath);
      return new Response(data, {
        status: 200,
        headers: { "content-type": mimeOf(filePath) }
      });
    } catch (e) {
      return new Response("Not found", { status: 404 });
    }
  });
}

function createWindow() {
  const win = new BrowserWindow({
    width: 460,
    height: 840,
    minWidth: 360,
    minHeight: 600,
    title: "周了个报",
    icon: path.join(__dirname, "icon.png"),
    autoHideMenuBar: true,
    backgroundColor: "#f3f1ec",
    webPreferences: {
      contextIsolation: true,
      nodeIntegration: false,
      webSecurity: false,
      backgroundThrottling: false
    }
  });
  win.setMenuBarVisibility(false);
  win.loadURL("app://zhoulegebao/index.html");
  win.webContents.setWindowOpenHandler(({ url }) => {
    shell.openExternal(url);
    return { action: "deny" };
  });
}

app.whenReady().then(() => {
  try {
    Menu.setApplicationMenu(null);
    registerAppProtocol();
    session.defaultSession.setPermissionRequestHandler((wc, permission, callback) => {
      callback(permission === "notifications" || permission === "media" ||
        permission === "clipboard-read" || permission === "clipboard-sanitized-write");
    });
    session.defaultSession.setPermissionCheckHandler((wc, permission) => {
      return permission === "notifications" || permission === "media" ||
        permission === "clipboard-read" || permission === "clipboard-sanitized-write";
    });
  } catch (e) { /* ignore */ }
  createWindow();
  app.on("activate", () => {
    if (BrowserWindow.getAllWindows().length === 0) createWindow();
  });
});

app.on("window-all-closed", () => {
  if (process.platform !== "darwin") app.quit();
});
