#!/bin/bash
# BioEstatR para macOS: comprueba R, instala lo necesario y abre la aplicacion.

export LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8
DIR="$(cd "$(dirname "$0")" && pwd)"
RAIZ="$(cd "$DIR/../.." && pwd)"

# Quita la marca de "descargado de internet" para que macOS no bloquee los scripts.
xattr -dr com.apple.quarantine "$RAIZ" 2>/dev/null

clear 2>/dev/null
echo "BioEstatR"
echo "Estadistica sin programar · Universidad de Granada"
echo

buscar_r() {
  for r in "$(command -v Rscript)" /Library/Frameworks/R.framework/Resources/bin/Rscript \
           /opt/homebrew/bin/Rscript /usr/local/bin/Rscript; do
    [ -n "$r" ] && [ -x "$r" ] && { echo "$r"; return; }
  done
}

RSCRIPT="$(buscar_r)"
if [ -z "$RSCRIPT" ]; then
  if command -v brew >/dev/null 2>&1; then
    echo "R no esta instalado. Instalandolo con Homebrew (puede pedir su contrasena)..."
    brew install --cask r && RSCRIPT="$(buscar_r)"
  fi
fi

if [ -z "$RSCRIPT" ]; then
  osascript -e 'display dialog "BioEstatR necesita R.\n\nSe abrira la pagina oficial de descarga. Instale R (el archivo .pkg para su Mac) y vuelva a abrir Instalar BioEstatR." buttons {"Abrir descarga de R"} default button 1 with title "BioEstatR" with icon caution' >/dev/null
  open "https://cloud.r-project.org/bin/macosx/"
  exit 1
fi

echo "Usando R: $RSCRIPT"
echo "La primera vez se descargan los paquetes necesarios (5-10 minutos)."
echo
"$RSCRIPT" "$RAIZ/instaladores/comun/iniciar.R" "$RAIZ"
