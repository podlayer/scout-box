#!/bin/bash
# Logs each hook event as one JSONL line to .claude/hooks/logs/<session-id>.jsonl.
# ./await reads that log; nothing else does. Wiring lives in .claude/settings.json.

INPUT=$(cat)
SID=$(jq -r '.session_id // empty' <<<"$INPUT")
[ -z "$SID" ] && exit 0

DIR="${CLAUDE_PROJECT_DIR:-.}/.claude/hooks/logs"
mkdir -p "$DIR"
jq -c '{t: (now|floor), event: .hook_event_name} +
       (if .tool_name then {tool: .tool_name} else {} end) +
       (if .tool_input.file_path then {path: .tool_input.file_path} else {} end) +
       (if .message then {message: .message} else {} end)' <<<"$INPUT" >> "$DIR/$SID.jsonl"
exit 0
