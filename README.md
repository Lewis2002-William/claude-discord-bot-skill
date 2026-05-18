# Claude Discord Bot Skill

A portable Claude Code skill for setting up, starting, stopping, and troubleshooting the official Discord channel bridge.

This repository does **not** include any Discord bot token, Claude session logs, or local access files.

## What It Does

- Starts Claude Code in the background with the Discord channel enabled.
- Restarts cleanly so old bot sessions do not conflict.
- Checks whether `plugin:discord:discord` is connected.
- Adds narrow local permissions for the Discord reply tool and the service script.
- Documents the new-computer setup flow.

## Install On Another Computer

Clone the repo:

```bash
git clone https://github.com/Lewis2002-William/claude-discord-bot-skill.git
```

Install the skill into Claude Code:

```bash
mkdir -p "$HOME/.claude/skills"
cp -R claude-discord-bot-skill/claude-discord-bot "$HOME/.claude/skills/"
```

Configure local permissions:

```bash
node "$HOME/.claude/skills/claude-discord-bot/scripts/configure-local-permissions.mjs"
```

Restart Claude Code after installing the skill so it can load the new skill metadata.

## First-Time Discord Setup

Install Claude Code and Bun:

```bash
curl -fsSL https://claude.ai/install.sh | bash
curl -fsSL https://bun.sh/install | bash
```

Start Claude Code:

```bash
claude
```

Inside Claude Code, install the Discord plugin:

```text
/plugin install discord@claude-plugins-official
/reload-plugins
```

Then configure your Discord bot token:

```text
/discord:configure <your-discord-bot-token>
```

Keep this token private. It is the bot's password.

## Start The Bot

After installation, tell Claude Code:

```text
启动 discord bot 服务
```

Or run the service script directly:

```bash
"$HOME/.claude/skills/claude-discord-bot/scripts/discord-bot-service.sh" restart
```

Expected success signal:

```text
plugin:discord:discord ... ✓ Connected
```

## Check Status

```bash
"$HOME/.claude/skills/claude-discord-bot/scripts/discord-bot-service.sh" status
```

## Stop The Bot

```bash
"$HOME/.claude/skills/claude-discord-bot/scripts/discord-bot-service.sh" stop
```

## Pair Your Discord User

DM your Discord bot. It should send a pairing code.

Inside Claude Code, approve the pairing:

```text
/discord:access pair <code>
```

After pairing, DM the bot again with `hi` to test.

## Troubleshooting

If Claude says `bun` is missing:

```bash
mkdir -p "$HOME/.local/bin"
ln -sf "$HOME/.bun/bin/bun" "$HOME/.local/bin/bun"
```

If the bot receives messages but does not reply, restart it:

```bash
"$HOME/.claude/skills/claude-discord-bot/scripts/discord-bot-service.sh" restart
```

If it asks permission every time it replies, run:

```bash
node "$HOME/.claude/skills/claude-discord-bot/scripts/configure-local-permissions.mjs"
```

Then restart the bot service.

## Important Safety Notes

- Do not commit `.env`, Discord bot tokens, or files under `$HOME/.claude/channels/discord`.
- Do not use `--dangerously-skip-permissions` for this workflow.
- The skill only allowlists the Discord reply tool and its own service script.
