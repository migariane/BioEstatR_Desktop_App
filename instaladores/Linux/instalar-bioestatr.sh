#!/bin/bash
# BioEstatR para Linux: comprueba R, instala lo necesario y abre la aplicacion.

export LANG=C.UTF-8 LC_ALL=C.UTF-8
DIR="$(cd "$(dirname "$0")" && pwd)"
RAIZ="$(cd "$DIR/../.." && pwd)"

echo "BioEstatR"
echo "Estadistica sin programar · Universidad de Granada"
echo

if ! command -v Rscript >/dev/null 2>&1; then
  echo "R no esta instalado. Instalandolo (se pedira su contrasena)..."
  . /etc/os-release 2>/dev/null
  case "$ID $ID_LIKE" in
    *debian*|*ubuntu*) sudo apt-get update && sudo apt-get install -y r-base r-base-dev libcurl4-openssl-dev libssl-dev libxml2-dev ;;
    *fedora*|*rhel*)   sudo dnf install -y R libcurl-devel openssl-devel libxml2-devel ;;
    *arch*)            sudo pacman -S --noconfirm r ;;
    *suse*)            sudo zypper install -y R-base R-base-devel ;;
    *) echo "Instale R desde https://cloud.r-project.org y vuelva a ejecutar este script."; exit 1 ;;
  esac
fi

# Lanzador en el menu de aplicaciones con el icono de BioEstatR.
mkdir -p "$HOME/.local/share/applications"
cat > "$HOME/.local/share/applications/bioestatr.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=BioEstatR
Comment=Estadistica sin programar
Exec=bash "$DIR/instalar-bioestatr.sh"
Icon=$RAIZ/instaladores/iconos/bioestatr.png
Terminal=true
Categories=Education;Science;
EOF
chmod +x "$HOME/.local/share/applications/bioestatr.desktop"

# Acceso directo en el escritorio, con el icono de BioEstatR.
ESCRITORIO="$(xdg-user-dir DESKTOP 2>/dev/null || echo "$HOME/Desktop")"
if [ -d "$ESCRITORIO" ]; then
  cp "$HOME/.local/share/applications/bioestatr.desktop" "$ESCRITORIO/bioestatr.desktop"
  chmod +x "$ESCRITORIO/bioestatr.desktop"
  gio set "$ESCRITORIO/bioestatr.desktop" metadata::trusted true 2>/dev/null
fi

echo "La primera vez se descargan y compilan los paquetes necesarios (10-15 minutos)."
echo
Rscript "$RAIZ/instaladores/comun/iniciar.R" "$RAIZ"
