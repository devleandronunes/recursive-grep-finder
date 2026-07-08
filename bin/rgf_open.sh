#!/usr/bin/env bash
# Abre o resultado. Editor conforme RGF_EDITOR_FILE (term|code).
#   term: editor de terminal (RGF_TERM_EDITOR, senao $EDITOR, senao nano) — +linha
#   code: VS Code (RGF_CODE_CMD, default 'code') — -g arquivo:linha
strip() { printf '%s' "$1" | sed 's/\x1b\[[0-9;]*m//g'; }
target="$(strip "$1")"; line="$(strip "$2")"; line="${line:-1}"
scope="$(cat "$RGF_SCOPE_FILE")"
mode="$(cat "$RGF_EDITOR_FILE" 2>/dev/null || echo term)"
code_cmd="${RGF_CODE_CMD:-code}"
term_ed="${RGF_TERM_EDITOR:-$EDITOR}"
case "$term_ed" in code|code-insiders|code*|"") term_ed="nano";; esac

if [ "$mode" = code ]; then
  if [ "$scope" = content ]; then exec "$code_cmd" -g "$target:$line"
  else                            exec "$code_cmd" "$target"; fi
else
  if [ "$scope" = content ]; then exec "$term_ed" "+$line" "$target"
  else                            exec "$term_ed" "$target"; fi
fi
