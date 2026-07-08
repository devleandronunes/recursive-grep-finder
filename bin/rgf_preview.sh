#!/usr/bin/env bash
strip() { printf '%s' "$1" | sed 's/\x1b\[[0-9;]*m//g'; }
BAT=bat; command -v batcat >/dev/null 2>&1 && BAT=batcat
target="$(strip "$1")"; line="$(strip "$2")"
case "$(cat "$RGF_SCOPE_FILE")" in
  content)
    line="${line:-1}"
    start=$(( line > 10 ? line - 10 : 1 ))
    "$BAT" --color=always --highlight-line "$line" --line-range "${start}:" -- "$target" ;;
  name)
    if [ -d "$target" ]; then ls -la --color=always -- "$target"
    else "$BAT" --color=always -- "$target"; fi ;;
esac
