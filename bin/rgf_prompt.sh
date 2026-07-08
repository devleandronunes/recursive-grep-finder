#!/usr/bin/env bash
case "$(cat "$RGF_SCOPE_FILE")" in content) s=CONT ;; name) s=NAME ;; esac
case "$(cat "$RGF_MODE_FILE")" in smart) m=SMART ;; sens) m=SENS ;; insens) m=INSENS ;; esac
flags=""
[ "$(cat "$RGF_BLACK_FILE" 2>/dev/null)" = on ] && flags="${flags}B"
[ "$(cat "$RGF_WHITE_FILE" 2>/dev/null)" = on ] && flags="${flags}W"
ed="$(cat "$RGF_EDITOR_FILE" 2>/dev/null || echo term)"
core="$s|$m"; [ -n "$flags" ] && core="$core|$flags"
printf '[%s] %s > ' "$core" "$ed"
