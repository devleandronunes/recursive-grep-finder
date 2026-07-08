#!/usr/bin/env bash
# Instalador do rgf (Recursive Grep Finder).
set -e
SRC="$(cd "$(dirname "$0")" && pwd)"
DEST="$HOME/.local/bin"
CFG="$HOME/.config/rgf"
mkdir -p "$DEST" "$CFG"

echo "Instalando scripts em $DEST"
for f in rgf rgf_search.sh rgf_preview.sh rgf_prompt.sh rgf_open.sh; do
  install -m 0755 "$SRC/bin/$f" "$DEST/$f"
  echo "  $f"
done

# Config: nao sobrescreve se o usuario ja tiver a sua
for f in ignore only; do
  if [ -f "$CFG/$f" ]; then
    echo "  mantido $CFG/$f (ja existe)"
  else
    cp "$SRC/config/$f" "$CFG/$f"
    echo "  criado  $CFG/$f (exemplo)"
  fi
done

# Garante ~/.local/bin no PATH via ~/.bashrc (idempotente)
MARK="# rgf: ~/.local/bin no PATH"
if ! printf '%s' ":$PATH:" | grep -q ":$DEST:"; then
  if [ -f "$HOME/.bashrc" ] && ! grep -qF "$MARK" "$HOME/.bashrc"; then
    {
      echo ""
      echo "$MARK"
      echo 'case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH";; esac'
    } >> "$HOME/.bashrc"
    echo "Adicionei $DEST ao PATH no ~/.bashrc. Rode: source ~/.bashrc"
  else
    echo "AVISO: adicione $DEST ao PATH manualmente."
  fi
fi

echo "Pronto. Dependencias: ripgrep fd-find fzf bat"
echo "Uso: rgf   (dentro de qualquer pasta)"
