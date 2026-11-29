
const express = require("express");
const session = require("express-session");
const helmet = require("helmet");
const path = require("path");

const app = express();

app.use(helmet({
  contentSecurityPolicy: false
}));

app.use(express.json());

app.use(session({
  name: "lapio.sid",
  secret: process.env.SESSION_SECRET,
  resave: false,
  saveUninitialized: false,
  cookie: {
    httpOnly: true,
    secure: true,
    sameSite: "strict",
    maxAge: 3600000
  }
}));

const PORT = process.env.PORT || 10000;

app.get("/health", (req, res) => {
  res.json({ status: "online", name: "LapioRenderPanel" });
});

app.get("/api/status", (req, res) => {
  res.json({
    panel: "LapioRenderPanel",
    status: "running",
    hosting: "Render"
  });
});

app.use(express.static(path.join(__dirname, "../portal")));

app.listen(PORT, "0.0.0.0", () => {
  console.log(`LapioRenderPanel running on ${PORT}`);
});
