#!/usr/bin/env bash
# Descarga la capa de identidad en _identidad/ desde la versión fijada en
# identidad.version. Usa el mismo script y el mismo contrato que la acción de
# core: descarga por el commit de la etiqueta y comprueba SHA256SUMS.
#
#   bash scripts/identidad.sh
#
# Sale 0 si la descarga y las huellas cuadran; 1 si la etiqueta no existe o
# algún archivo no coincide.

set -euo pipefail

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
VERSION_FILE="$RAIZ/identidad.version"
# El ejecutor se fija por commit y huella, no por etiqueta: una etiqueta puede
# moverse y este script se ejecuta en local y en CI. Al cambiar el ejecutor se
# actualizan estos dos valores; el `uses:` del workflow se fija aparte.
ACCION_COMMIT="af1497de393e18b0bc2db0589295c0b977fab328"
ACCION_SHA256="35e11fa5dc1abb07029d61d178278f412644e2f6fa75fbbabadeda2679b824e7"
REPO="lanuzalorenzo/core"

if [ ! -f "$VERSION_FILE" ]; then
  echo "identidad: falta identidad.version con la versión del paquete" >&2
  exit 1
fi

version="$(tr -d '[:space:]' < "$VERSION_FILE")"
if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "identidad: versión inválida '$version' en identidad.version" >&2
  exit 1
fi

descarga="$(mktemp)"
trampa() { rm -f "$descarga"; }
trap trampa EXIT

curl -sSfL "https://raw.githubusercontent.com/$REPO/$ACCION_COMMIT/actions/identidad/identidad.sh" \
  -o "$descarga"
printf '%s  %s\n' "$ACCION_SHA256" "$descarga" | sha256sum -c - --quiet || {
  echo "identidad: el ejecutor descargado no coincide con la huella fijada" >&2
  exit 1
}
WORKSPACE="$RAIZ" INPUT_VERSION="identidad-v$version" INPUT_DESTINO="_identidad" \
  INPUT_REPO="$REPO" bash "$descarga"
