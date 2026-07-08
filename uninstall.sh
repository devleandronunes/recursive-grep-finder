#!/usr/bin/env bash
# Remove os scripts do rgf. NAO apaga ~/.config/rgf (suas listas) por seguranca.
set -e
DEST="$HOME/.local/bin"
for f in rgf rgf_search.sh rgf_preview.sh rgf_prompt.sh rgf_open.sh; do
  rm -f "$DEST/$f" && echo "removido $DEST/$f"
done
echo "Config em ~/.config/rgf foi mantida. Apague manualmente se quiser."
