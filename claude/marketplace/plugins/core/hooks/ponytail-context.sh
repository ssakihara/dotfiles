#!/usr/bin/env bash
# gh skill で入れた ponytail スキルの本文を additionalContext として渡し、毎回自動でオンにする。
# スキルが未インストールなら何もしない。
set -euo pipefail

event="$1"
skill_file="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills/ponytail/SKILL.md"

[ -f "$skill_file" ] || exit 0

body="$(awk 'NR == 1 && /^---$/ { in_fm = 1; next } in_fm && /^---$/ { in_fm = 0; next } !in_fm' "$skill_file")"

jq -n --arg event "$event" --arg ctx "$body" \
  '{hookSpecificOutput: {hookEventName: $event, additionalContext: $ctx}}'
