#!/usr/bin/env node
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";

const scriptPath = fileURLToPath(import.meta.url);
const skillDir = path.resolve(path.dirname(scriptPath), "..");
const serviceScript = path.join(skillDir, "scripts", "discord-bot-service.sh");
const settingsPath = path.join(os.homedir(), ".claude", "settings.local.json");

const required = [
  "mcp__plugin_discord_discord__reply",
  `Bash(${serviceScript})`,
  `Bash(${serviceScript} *)`,
];

fs.mkdirSync(path.dirname(settingsPath), { recursive: true });

let settings = {};
if (fs.existsSync(settingsPath)) {
  settings = JSON.parse(fs.readFileSync(settingsPath, "utf8"));
}

settings.permissions ??= {};
settings.permissions.allow ??= [];

for (const item of required) {
  if (!settings.permissions.allow.includes(item)) {
    settings.permissions.allow.push(item);
  }
}

fs.writeFileSync(settingsPath, `${JSON.stringify(settings, null, 2)}\n`);
fs.chmodSync(serviceScript, 0o755);

console.log(`Updated ${settingsPath}`);
for (const item of required) {
  console.log(`allowed: ${item}`);
}
