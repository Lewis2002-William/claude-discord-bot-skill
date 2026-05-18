# Portable Setup Checklist

Use this checklist on a new Mac or Linux computer after copying this folder to:

```bash
$HOME/.claude/skills/claude-discord-bot
```

## 1. Install Requirements

Claude Code CLI:

```bash
curl -fsSL https://claude.ai/install.sh | bash
```

Bun runtime:

```bash
curl -fsSL https://bun.sh/install | bash
```

If `bun` is installed but Claude Code cannot find it:

```bash
mkdir -p "$HOME/.local/bin"
ln -sf "$HOME/.bun/bin/bun" "$HOME/.local/bin/bun"
```

## 2. Install Discord Plugin

Start Claude Code:

```bash
claude
```

Inside Claude Code, run:

```text
/plugin install discord@claude-plugins-official
/reload-plugins
```

## 3. Configure Discord Bot Token

In Discord Developer Portal, create an application and bot. Enable `Message Content Intent`.

Inside Claude Code, run:

```text
/discord:configure <your-discord-bot-token>
```

Never paste the token into public chat or commit it to Git.

## 4. Configure Local Permissions

Run:

```bash
node "$HOME/.claude/skills/claude-discord-bot/scripts/configure-local-permissions.mjs"
```

This allowlists only:

- `mcp__plugin_discord_discord__reply`
- the local service script

It intentionally does not enable `--dangerously-skip-permissions`.

## 5. Start Service

Run:

```bash
"$HOME/.claude/skills/claude-discord-bot/scripts/discord-bot-service.sh" restart
```

Expected success signal:

```text
plugin:discord:discord ... ✓ Connected
```

## 6. Pair Your Discord User

DM the bot from Discord. It should send a pairing code.

Inside Claude Code, approve the user:

```text
/discord:access pair <code>
```

For your own user ID, you can also allow directly:

```text
/discord:access allow <discord-user-id>
```

## 7. Test Reply

DM the bot:

```text
hi
```

If a `Permission: mcp...reply` message appears, approve `Allow` once. After local permissions are configured and the service is restarted, it should not ask every time.

## Common Fixes

Check status:

```bash
"$HOME/.claude/skills/claude-discord-bot/scripts/discord-bot-service.sh" status
```

Stop service:

```bash
"$HOME/.claude/skills/claude-discord-bot/scripts/discord-bot-service.sh" stop
```

If it only shows typing, restart:

```bash
"$HOME/.claude/skills/claude-discord-bot/scripts/discord-bot-service.sh" restart
```

If reply fails with `channel ... is not allowlisted`, inspect:

```bash
$HOME/.claude/channels/discord/access.json
```

Make sure the Discord user ID is in `allowFrom`. If needed for DM channel reply gating, add the DM channel ID under `groups` with `requireMention: false`.
