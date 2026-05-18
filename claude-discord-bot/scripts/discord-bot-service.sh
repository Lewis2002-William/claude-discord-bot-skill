#!/usr/bin/env bash
set -euo pipefail

SESSION_NAME="${DISCORD_BOT_SESSION_NAME:-claude-discord-bot}"
PROJECT_DIR="${DISCORD_BOT_PROJECT_DIR:-$HOME}"
CHANNEL="${DISCORD_BOT_CHANNEL:-plugin:discord@claude-plugins-official}"
STATE_DIR="${DISCORD_STATE_DIR:-$HOME/.claude/channels/discord}"
LOG_FILE="${DISCORD_BOT_LOG:-$STATE_DIR/service.log}"
PID_FILE="$STATE_DIR/service.pid"

find_claude() {
  if [ -n "${CLAUDE_BIN:-}" ] && [ -x "$CLAUDE_BIN" ]; then
    printf '%s\n' "$CLAUDE_BIN"
    return
  fi

  if command -v claude >/dev/null 2>&1; then
    command -v claude
    return
  fi

  for candidate in "$HOME/.local/bin/claude" "$HOME/.claude/local/claude"; do
    if [ -x "$candidate" ]; then
      printf '%s\n' "$candidate"
      return
    fi
  done

  return 1
}

CLAUDE_BIN="$(find_claude || true)"
CLAUDE_CMD="${CLAUDE_BIN:-claude} --channels $CHANNEL"

usage() {
  cat <<'EOF'
Usage: discord-bot-service.sh [start|restart|stop|status]

start/restart  Stop old Discord bot sessions, then start a fresh one.
stop           Stop the Discord bot background service.
status         Show process and MCP health.
EOF
}

ensure_ready() {
  if [ -z "$CLAUDE_BIN" ] || [ ! -x "$CLAUDE_BIN" ]; then
    echo "ERROR: Claude Code CLI was not found. Install Claude Code first, then retry." >&2
    exit 1
  fi

  if ! command -v bun >/dev/null 2>&1; then
    if [ -x "$HOME/.bun/bin/bun" ]; then
      mkdir -p "$HOME/.local/bin"
      ln -sf "$HOME/.bun/bin/bun" "$HOME/.local/bin/bun"
      export PATH="$HOME/.local/bin:$PATH"
    fi
  fi

  if ! command -v bun >/dev/null 2>&1; then
    echo "ERROR: Bun was not found. Install with: curl -fsSL https://bun.sh/install | bash" >&2
    exit 1
  fi

  mkdir -p "$STATE_DIR"

  if [ ! -f "$STATE_DIR/.env" ] && [ -z "${DISCORD_BOT_TOKEN:-}" ]; then
    echo "WARNING: Discord token is not configured yet."
    echo "Run inside Claude Code: /discord:configure <your-discord-bot-token>"
  fi
}

matching_claude_pids() {
  ps ax -o pid= -o command= | while read -r pid command; do
    if [[ "$command" == *"$CLAUDE_CMD"* ]]; then
      echo "$pid"
    fi
  done
}

stop_service() {
  if command -v screen >/dev/null 2>&1; then
    screen -S "$SESSION_NAME" -X quit >/dev/null 2>&1 || true
  fi

  if [ -f "$PID_FILE" ]; then
    old_pid="$(cat "$PID_FILE" 2>/dev/null || true)"
    if [ -n "$old_pid" ]; then
      kill "$old_pid" >/dev/null 2>&1 || true
    fi
    rm -f "$PID_FILE"
  fi

  sleep 1
  while read -r pid; do
    [ -n "$pid" ] || continue
    kill "$pid" >/dev/null 2>&1 || true
  done < <(matching_claude_pids)
}

start_service() {
  ensure_ready
  stop_service

  if command -v screen >/dev/null 2>&1; then
    screen -dmS "$SESSION_NAME" bash -lc "cd '$PROJECT_DIR' && exec '$CLAUDE_BIN' --channels '$CHANNEL' >>'$LOG_FILE' 2>&1"
  else
    nohup bash -lc "cd '$PROJECT_DIR' && exec '$CLAUDE_BIN' --channels '$CHANNEL'" >>"$LOG_FILE" 2>&1 &
    echo "$!" > "$PID_FILE"
  fi

  sleep 3
}

status_service() {
  echo "Service session:"
  if command -v screen >/dev/null 2>&1; then
    screen -ls | sed -n "/${SESSION_NAME}/p" || true
  elif [ -f "$PID_FILE" ]; then
    echo "pid $(cat "$PID_FILE") from $PID_FILE"
  else
    echo "no screen command and no pid file"
  fi
  echo

  echo "Claude Discord bot processes:"
  matching_claude_pids | while read -r pid; do
    ps -p "$pid" -o pid= -o command= || true
  done
  echo

  echo "Discord MCP health:"
  if [ -n "$CLAUDE_BIN" ] && [ -x "$CLAUDE_BIN" ]; then
    "$CLAUDE_BIN" mcp list 2>/dev/null | sed -n '/plugin:discord:discord/p' || true
  else
    echo "Claude Code CLI not found."
  fi
}

case "${1:-restart}" in
  start|restart)
    start_service
    echo "Discord bot service started."
    status_service
    ;;
  stop)
    stop_service
    echo "Discord bot service stopped."
    ;;
  status)
    ensure_ready
    status_service
    ;;
  -h|--help|help)
    usage
    ;;
  *)
    usage
    exit 2
    ;;
esac
