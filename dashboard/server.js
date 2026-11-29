const express = require("express");
const session = require("express-session");
const httpProxy = require("http-proxy");
const path = require("path");
const crypto = require("crypto");

const app = express();
const server = require("http").createServer(app);

const PORT = process.env.PORT || 10000;
const JUPYTER_TOKEN = process.env.JUPYTER_TOKEN;
const ADMIN_PASSWORD = process.env.ADMIN_PASSWORD;

if (!process.env.SESSION_SECRET || !JUPYTER_TOKEN || !ADMIN_PASSWORD) {
  throw new Error("Missing required environment variables.");
}

app.set("trust proxy", 1);
app.use(express.json());

app.use(session({
  name: "lapio.sid",
  secret: process.env.SESSION_SECRET,
  resave: false,
  saveUninitialized: false,
  cookie: {
    httpOnly: true,
    secure: true,
    sameSite: "lax",
    maxAge: 8 * 60 * 60 * 1000
  }
}));

const proxy = httpProxy.createProxyServer({
  target: "http://127.0.0.1:8888",
  changeOrigin: true,
  ws: true
});

proxy.on("error", (err, req, res) => {
  console.error("Jupyter proxy error:", err.message);

  if (res && !res.headersSent) {
    res.writeHead(502, { "Content-Type": "text/plain" });
    res.end("JupyterLab is temporarily unavailable.");
  }
});

function requireAuth(req, res, next) {
  if (req.session && req.session.authenticated === true) {
    return next();
  }

  res.status(401).json({ error: "Please log in first." });
}

function safeEqual(a, b) {
  const first = Buffer.from(String(a));
  const second = Buffer.from(String(b));

  return first.length === second.length &&
    crypto.timingSafeEqual(first, second);
}

app.get("/health", (req, res) => {
  res.json({
    status: "online",
    name: "LapioRenderPanel"
  });
});

app.post("/api/login", (req, res, next) => {
  const password = req.body && req.body.password;

  if (typeof password !== "string" ||
      !safeEqual(password, ADMIN_PASSWORD)) {
    return res.status(401).json({
      error: "Incorrect password."
    });
  }

  req.session.regenerate((err) => {
    if (err) return next(err);

    req.session.authenticated = true;

    req.session.save((saveError) => {
      if (saveError) return next(saveError);

      res.json({ success: true });
    });
  });
});

app.post("/api/logout", requireAuth, (req, res, next) => {
  req.session.destroy((err) => {
    if (err) return next(err);

    res.clearCookie("lapio.sid");
    res.json({ success: true });
  });
});

app.get("/api/me", (req, res) => {
  res.json({
    authenticated: !!(
      req.session && req.session.authenticated
    )
  });
});

app.get("/api/jupyter-url", requireAuth, (req, res) => {
  res.json({
    url: "/jupyter/lab?token=" +
      encodeURIComponent(JUPYTER_TOKEN)
  });
});

app.use("/jupyter", requireAuth, (req, res) => {
  req.url = req.baseUrl + req.url;
  proxy.web(req, res);
});

app.use(express.static(path.join(__dirname, "../portal")));

server.on("upgrade", (req, socket, head) => {
  if (req.url && req.url.startsWith("/jupyter/")) {
    // Jupyter validates the token on WebSocket connections.
    proxy.ws(req, socket, head);
  } else {
    socket.destroy();
  }
});

server.listen(PORT, "0.0.0.0", () => {
  console.log(`LapioRenderPanel running on port ${PORT}`);
});
