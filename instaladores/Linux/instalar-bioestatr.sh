#!/bin/bash
# BioEstatR para Linux: instala R y las librerias del sistema que falten,
# prepara los paquetes de R y abre la aplicacion.

export LANG=C.UTF-8 LC_ALL=C.UTF-8
DIR="$(cd "$(dirname "$0")" && pwd)"
RAIZ="$(cd "$DIR/../.." && pwd)"

echo "BioEstatR"
echo "Estadistica sin programar · Universidad de Granada"
echo

SUDO=""; [ "$(id -u)" -ne 0 ] && SUDO="sudo"
. /etc/os-release 2>/dev/null

# R y las librerias que necesitan los paquetes (xml2, openssl, curl y los
# graficos de officer: fuentes, png, jpeg, tiff, webp). Solo se instala lo que falta.
case "$ID $ID_LIKE" in
  *debian*|*ubuntu*)
    # R de los repositorios de la distribucion suele ser antiguo (Ubuntu 22.04 trae R 4.1).
    # Los paquetes necesitan R >= 4.4: se usa el repositorio oficial de CRAN, como recomienda R.
    if ! Rscript -e 'quit(status = getRversion() < "4.4")' >/dev/null 2>&1; then
      echo "Configurando el repositorio oficial de R (CRAN) para instalar una version actual..."
      $SUDO apt-get update && $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends ca-certificates curl gnupg || exit 1
      if [ -n "$UBUNTU_CODENAME" ]; then
        curl -fsSL https://cloud.r-project.org/bin/linux/ubuntu/marutter_pubkey.asc | $SUDO tee /etc/apt/trusted.gpg.d/cran_ubuntu_key.asc >/dev/null
        echo "deb https://cloud.r-project.org/bin/linux/ubuntu ${UBUNTU_CODENAME}-cran40/" | $SUDO tee /etc/apt/sources.list.d/cran-r.list >/dev/null
      elif [ "$ID" = "debian" ]; then
        # Clave publicada por CRAN para sus repositorios de Debian.
        $SUDO mkdir -p /etc/apt/keyrings
        curl -fsSL "https://keyserver.ubuntu.com/pks/lookup?op=get&search=0xBA4EE5DE858FFFA7CFD8563908FC7B745769E9E4" | $SUDO tee /etc/apt/keyrings/cran_debian.asc >/dev/null
        echo "deb [signed-by=/etc/apt/keyrings/cran_debian.asc] https://cloud.r-project.org/bin/linux/debian ${VERSION_CODENAME}-cran40/" | $SUDO tee /etc/apt/sources.list.d/cran-r.list >/dev/null
      fi
      $SUDO apt-get update && $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y r-base r-base-dev r-recommended || exit 1
    fi
    PAQ="r-base r-base-dev build-essential libcurl4-openssl-dev libssl-dev libxml2-dev
         libfontconfig1-dev libfreetype-dev libharfbuzz-dev libfribidi-dev libpng-dev
         libjpeg-dev libtiff-dev libwebp-dev zlib1g-dev xdg-utils"
    FALTAN=$(for p in $PAQ; do dpkg-query -W -f='${Status}' "$p" 2>/dev/null | grep -q "ok installed" || echo "$p"; done)
    if [ -n "$FALTAN" ]; then
      echo "Instalando librerias del sistema (se pedira su contrasena)..."
      $SUDO apt-get update && $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y $FALTAN || exit 1
    fi ;;
  *rhel*|*centos*|*fedora*)
    if [ "$ID" != "fedora" ] && ! rpm -q epel-release >/dev/null 2>&1; then
      echo "Activando EPEL, donde esta R para esta distribucion..."
      $SUDO dnf install -y epel-release dnf-plugins-core && $SUDO dnf config-manager --set-enabled crb || exit 1
    fi
    PAQ="R-core R-core-devel gcc gcc-c++ gcc-gfortran make libcurl-devel openssl-devel libxml2-devel
         fontconfig-devel freetype-devel harfbuzz-devel fribidi-devel libpng-devel
         libjpeg-turbo-devel libtiff-devel libwebp-devel zlib-devel xdg-utils"
    FALTAN=$(for p in $PAQ; do rpm -q "$p" >/dev/null 2>&1 || echo "$p"; done)
    if [ -n "$FALTAN" ]; then
      echo "Instalando librerias del sistema (se pedira su contrasena)..."
      $SUDO dnf install -y --refresh $FALTAN || exit 1
    fi ;;
  *suse*)
    PAQ="R-base R-base-devel gcc gcc-c++ gcc-fortran make libcurl-devel libopenssl-devel libxml2-devel
         fontconfig-devel freetype2-devel harfbuzz-devel fribidi-devel libpng16-devel
         libjpeg8-devel libtiff-devel libwebp-devel zlib-devel xdg-utils"
    FALTAN=$(for p in $PAQ; do rpm -q "$p" >/dev/null 2>&1 || echo "$p"; done)
    if [ -n "$FALTAN" ]; then
      echo "Instalando librerias del sistema (se pedira su contrasena)..."
      $SUDO zypper --non-interactive refresh && $SUDO zypper --non-interactive install $FALTAN || exit 1
    fi ;;
  *arch*)
    $SUDO pacman -Syu --needed --noconfirm r base-devel gcc-fortran curl openssl libxml2 fontconfig \
      freetype2 harfbuzz fribidi libpng libjpeg-turbo libtiff libwebp xdg-utils || exit 1 ;;
  *)
    if ! command -v Rscript >/dev/null 2>&1; then
      echo "Instale R desde https://cloud.r-project.org y vuelva a ejecutar este script."; exit 1
    fi ;;
esac

if ! command -v Rscript >/dev/null 2>&1; then
  echo "No se pudo instalar R. Instalelo desde https://cloud.r-project.org y vuelva a ejecutar este script."
  exit 1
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

echo "La primera vez se descargan los paquetes necesarios (5-15 minutos)."
echo
Rscript "$RAIZ/instaladores/comun/iniciar.R" "$RAIZ"
