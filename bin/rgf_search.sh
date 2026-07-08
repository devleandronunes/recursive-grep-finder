#!/usr/bin/env bash
# Busca conforme escopo, case e listas (black/white).
# Query:
#   "alvo // filtro"  -> filtro cruzado (conteudo<->nome)
#   token "+glob"     -> inclui so nesse glob (whitelist ad-hoc, so nesta busca)
#   token "-glob"     -> exclui esse glob     (blacklist ad-hoc, so nesta busca)
# Config fixa: $RGF_CONFIG_DIR (default ~/.config/rgf): 'ignore' e 'only'.
# Toggles das listas de arquivo: RGF_BLACK_FILE, RGF_WHITE_FILE (on|off).
q="$1"

# --- extrai tokens +glob / -glob da query (ad-hoc) ---
adhoc_white=(); adhoc_black=(); rest=""
read -ra _toks <<< "$q"
for t in "${_toks[@]}"; do
  case "$t" in
    +?*) adhoc_white+=("${t#+}") ;;
    -?*) adhoc_black+=("${t#-}") ;;
    *)   rest="${rest:+$rest }$t" ;;
  esac
done
q="$rest"

# --- separa alvo // filtro ---
if [[ "$q" == *" // "* ]]; then
  primary="${q%% // *}"; filter="${q#* // }"
else
  primary="$q"; filter=""
fi

FD=fd; command -v fd >/dev/null 2>&1 || FD=fdfind
case "$(cat "$RGF_MODE_FILE")" in
  smart)  rgc="--smart-case";     fdc="" ;;
  sens)   rgc="--case-sensitive"; fdc="--case-sensitive" ;;
  insens) rgc="--ignore-case";    fdc="--ignore-case" ;;
esac
to_glob() { case "$1" in *[\*\?\[/]*) printf '%s' "$1";; *) printf '*%s*' "$1";; esac; }

CFG="${RGF_CONFIG_DIR:-$HOME/.config/rgf}"
IGNORE="$CFG/ignore"; ONLY="$CFG/only"
blk="$(cat "$RGF_BLACK_FILE" 2>/dev/null || echo on)"
wht="$(cat "$RGF_WHITE_FILE" 2>/dev/null || echo on)"

# blacklist de arquivo (--ignore-file nativo)
ignore_args=()
[ "$blk" = on ] && [ -s "$IGNORE" ] && ignore_args=(--ignore-file "$IGNORE")

# whitelist de arquivo + ad-hoc (+glob) juntas
white=()
if [ "$wht" = on ] && [ -s "$ONLY" ]; then
  while IFS= read -r ln; do
    [ -z "$ln" ] && continue; case "$ln" in \#*) continue;; esac
    white+=("$ln")
  done < "$ONLY"
fi
white+=("${adhoc_white[@]}")

# blacklist ad-hoc (-glob): sempre aplica, mesmo com Ctrl-B off
ab_rg=(); ab_fd=()
for p in "${adhoc_black[@]}"; do ab_rg+=(--glob "!$p"); ab_fd+=(--exclude "$p"); done

# whitelist -> args nativos do rg e pos-filtro do fd
glob2ere() { printf '%s' "$1" | sed -e 's/[.[\()+^$]/\\&/g' -e 's/\*/.*/g' -e 's/?/./g'; }
white_grep() {
  if [ ${#white[@]} -eq 0 ]; then cat; return; fi
  local ere="" p; for p in "${white[@]}"; do ere="${ere:+$ere|}$(glob2ere "$p")"; done
  grep -E -- "$ere"
}
rg_white=(); for p in "${white[@]}"; do rg_white+=(--glob "$p"); done

CORE=(--glob '!.git' --glob '!node_modules' --glob '!bin' --glob '!obj')

case "$(cat "$RGF_SCOPE_FILE")" in
  content)
    gargs=(); [ -n "$filter" ] && gargs=(--glob "$(to_glob "$filter")")
    rg --column --line-number --no-heading --color=always $rgc \
       "${rg_white[@]}" "${gargs[@]}" "${ignore_args[@]}" "${CORE[@]}" "${ab_rg[@]}" \
       -- "$primary" . ;;
  name)
    if [ -z "$filter" ]; then
      "$FD" --color=always $fdc "${ignore_args[@]}" "${ab_fd[@]}" \
         --exclude .git --exclude node_modules --exclude bin --exclude obj \
         -- "$primary" . | white_grep
    else
      rg -l --color=always $rgc \
         "${rg_white[@]}" "${ignore_args[@]}" "${CORE[@]}" "${ab_rg[@]}" \
         --glob "$(to_glob "$primary")" -- "$filter" .
    fi ;;
esac
