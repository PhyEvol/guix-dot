#!/usr/bin/env bash
# Instala Guix System en el portátil usando config-laptop.scm.
# Debe ejecutarse desde el medio de instalación de Guix, con la partición raíz
# montada en /mnt y la partición EFI montada en /mnt/boot.
#
# Antes de correrlo, asegurate de haber actualizado los canales:
#   guix pull -C channels.scm

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="$SCRIPT_DIR/config-laptop.scm"

if [[ ! -f "$CONFIG" ]]; then
  echo "Error: no se encontró $CONFIG" >&2
  exit 1
fi

if ! mountpoint -q /mnt; then
  echo "Error: /mnt no es un punto de montaje. Montá primero la raíz (guix-root)." >&2
  exit 1
fi

if ! mountpoint -q /mnt/boot; then
  echo "Error: /mnt/boot no es un punto de montaje. Montá primero la partición EFI (BOOT)." >&2
  exit 1
fi

GUIX="$(command -v guix || true)"
if [[ -z "$GUIX" ]]; then
  echo "Error: guix no está en PATH." >&2
  exit 1
fi

echo "==> Autorizando la clave de sustitutos de Nonguix"
sudo "$GUIX" archive --authorize <<'EOF'
(public-key (ecc (curve Ed25519) (q #C1FD53E5D4CE971933EC50C9F307AE2171A2D3B52C804642A7A35F84F3A4EA98#)))
EOF

echo "==> Instalando Guix System en /mnt con $CONFIG"
sudo "$GUIX" system init /mnt "$CONFIG" \
  --substitute-urls='https://ci.guix.gnu.org https://bordeaux.guix.gnu.org https://substitutes.nonguix.org'

echo "==> Instalación terminada. Reiniciá el portátil."
