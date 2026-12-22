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

# apt-get update sin pararse si algun repositorio ajeno falla: se avisa y se sigue con el resto.
actualizar_apt() {
  $SUDO apt-get update || echo "Aviso: algun repositorio del sistema no responde; se continua con los demas."
  return 0
}

# Descargas con curl o wget, segun cual tenga el sistema.
existe_url() { curl -fsI "$1" >/dev/null 2>&1 || wget -q --spider "$1" 2>/dev/null; }
descargar() { curl -fsSL "$1" 2>/dev/null || wget -qO- "$1"; }
. /etc/os-release 2>/dev/null

# R y las librerias que necesitan los paquetes (xml2, openssl, curl y los
# graficos de officer: fuentes, png, jpeg, tiff, webp; libuv para fs, que desde su version 2.0
# ya no se compila sin ella, y sin fs no hay shiny). Solo se instala lo que falta.
case "$ID $ID_LIKE" in
  *debian*|*ubuntu*)
    # R de los repositorios de la distribucion puede ser antiguo (Ubuntu 22.04 trae R 4.1) y los
    # paquetes necesitan R >= 4.4. Si CRAN publica repositorio para esta version (solo las LTS de
    # Ubuntu y las estables de Debian), se usa; si no, vale el R de la distribucion, que en esas
    # versiones ya es reciente.
    if [ -n "$UBUNTU_CODENAME" ]; then CRAN_APT="https://cloud.r-project.org/bin/linux/ubuntu"; CODIGO="$UBUNTU_CODENAME"
    else CRAN_APT="https://cloud.r-project.org/bin/linux/debian"; CODIGO="$VERSION_CODENAME"; fi
    if existe_url "$CRAN_APT/${CODIGO}-cran40/Release"; then CRAN_OK=1; else CRAN_OK=""; fi
    # Si CRAN no tiene repositorio para esta version, se desactiva cualquier entrada de R
    # que apunte a el (de un intento anterior o anadida a mano): sin ella apt deja de fallar
    # con "no tiene un fichero Release". Se guarda una copia para poder restaurarla.
    if [ -z "$CRAN_OK" ]; then
      for f in /etc/apt/sources.list.d/*.list /etc/apt/sources.list.d/*.sources; do
        [ -f "$f" ] && grep -qE "r-project\.org/bin/linux|cran\.rstudio\.com/bin/linux" "$f" || continue
        echo "Desactivando el repositorio de R que no existe para esta version: $f"
        $SUDO mv "$f" "$f.desactivado-bioestatr"
      done
      if grep -qE "^[^#].*(r-project\.org|cran\.rstudio\.com)/bin/linux" /etc/apt/sources.list 2>/dev/null; then
        echo "Desactivando el repositorio de R en /etc/apt/sources.list (copia en sources.list.bioestatr)"
        $SUDO cp /etc/apt/sources.list /etc/apt/sources.list.bioestatr
        $SUDO sed -i -E '/(r-project\.org|cran\.rstudio\.com)\/bin\/linux/ s/^([^#])/# \1/' /etc/apt/sources.list
      fi
    fi
    if [ -n "$CRAN_OK" ] && ! Rscript -e 'quit(status = getRversion() < "4.4")' >/dev/null 2>&1; then
      echo "Configurando el repositorio oficial de R (CRAN) para instalar una version actual..."
      actualizar_apt && $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends ca-certificates curl gnupg || exit 1
      $SUDO mkdir -p /etc/apt/keyrings
      if [ -n "$UBUNTU_CODENAME" ]; then
        descargar https://cloud.r-project.org/bin/linux/ubuntu/marutter_pubkey.asc | $SUDO tee /etc/apt/keyrings/cran_r.asc >/dev/null
      else
        # Clave publicada por CRAN para sus repositorios de Debian.
        descargar "https://keyserver.ubuntu.com/pks/lookup?op=get&search=0xBA4EE5DE858FFFA7CFD8563908FC7B745769E9E4" | $SUDO tee /etc/apt/keyrings/cran_r.asc >/dev/null
      fi
      echo "deb [signed-by=/etc/apt/keyrings/cran_r.asc] $CRAN_APT ${CODIGO}-cran40/" | $SUDO tee /etc/apt/sources.list.d/cran-r.list >/dev/null
      actualizar_apt && $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y r-base r-base-dev r-recommended || exit 1
    fi
    PAQ="r-base r-base-dev build-essential libcurl4-openssl-dev libssl-dev libxml2-dev
         libfontconfig1-dev libfreetype-dev libharfbuzz-dev libfribidi-dev libpng-dev
         libjpeg-dev libtiff-dev libwebp-dev zlib1g-dev libuv1-dev xdg-utils"
    FALTAN=$(for p in $PAQ; do dpkg-query -W -f='${Status}' "$p" 2>/dev/null | grep -q "ok installed" || echo "$p"; done)
    if [ -n "$FALTAN" ]; then
      echo "Instalando librerias del sistema (se pedira su contrasena)..."
      actualizar_apt && $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y $FALTAN || exit 1
    fi ;;
  *rhel*|*centos*|*fedora*)
    if [ "$ID" != "fedora" ] && ! rpm -q epel-release >/dev/null 2>&1; then
      echo "Activando EPEL, donde esta R para esta distribucion..."
      $SUDO dnf install -y epel-release dnf-plugins-core && $SUDO dnf config-manager --set-enabled crb || exit 1
    fi
    PAQ="R-core R-core-devel gcc gcc-c++ gcc-gfortran make libcurl-devel openssl-devel libxml2-devel
         fontconfig-devel freetype-devel harfbuzz-devel fribidi-devel libpng-devel
         libjpeg-turbo-devel libtiff-devel libwebp-devel zlib-devel libuv-devel xdg-utils"
    FALTAN=$(for p in $PAQ; do rpm -q "$p" >/dev/null 2>&1 || echo "$p"; done)
    if [ -n "$FALTAN" ]; then
      echo "Instalando librerias del sistema (se pedira su contrasena)..."
      $SUDO dnf install -y --refresh $FALTAN || exit 1
    fi ;;
  *suse*)
    PAQ="R-base R-base-devel gcc gcc-c++ gcc-fortran make libcurl-devel libopenssl-devel libxml2-devel
         fontconfig-devel freetype2-devel harfbuzz-devel fribidi-devel libpng16-devel
         libjpeg8-devel libtiff-devel libwebp-devel zlib-devel libuv-devel xdg-utils"
    FALTAN=$(for p in $PAQ; do rpm -q "$p" >/dev/null 2>&1 || echo "$p"; done)
    if [ -n "$FALTAN" ]; then
      echo "Instalando librerias del sistema (se pedira su contrasena)..."
      $SUDO zypper --non-interactive refresh && $SUDO zypper --non-interactive install $FALTAN || exit 1
    fi ;;
  *arch*)
    $SUDO pacman -Syu --needed --noconfirm r base-devel gcc-fortran curl openssl libxml2 fontconfig \
      freetype2 harfbuzz fribidi libpng libjpeg-turbo libtiff libwebp libuv xdg-utils || exit 1 ;;
  *)
    if ! command -v Rscript >/dev/null 2>&1; then
      echo "Instale R desde https://cloud.r-project.org y vuelva a ejecutar este script."; exit 1
    fi ;;
esac

if ! command -v Rscript >/dev/null 2>&1; then
  echo "No se pudo instalar R. Instalelo desde https://cloud.r-project.org y vuelva a ejecutar este script."
  exit 1
fi

# Lanzador en el menu de aplicaciones con el icono de BioEstatR. El icono se registra en el
# tema de iconos del usuario para que el menu y el dock lo muestren.
mkdir -p "$HOME/.local/share/applications" "$HOME/.local/share/icons/hicolor/512x512/apps"
cp "$RAIZ/instaladores/iconos/bioestatr.png" "$HOME/.local/share/icons/hicolor/512x512/apps/bioestatr.png"
cat > "$HOME/.local/share/applications/bioestatr.desktop" <<EOF
[Desktop Entry]
Type=Application
Version=1.0
Name=BioEstatR
GenericName=Bioestadistica
Comment=Estadistica sin programar
Exec=bash "$DIR/instalar-bioestatr.sh"
Icon=bioestatr
Terminal=true
Categories=Education;Science;
Keywords=estadistica;bioestadistica;R;
StartupNotify=true
EOF
chmod +x "$HOME/.local/share/applications/bioestatr.desktop"
update-desktop-database "$HOME/.local/share/applications" >/dev/null 2>&1
gtk-update-icon-cache -q -t "$HOME/.local/share/icons/hicolor" >/dev/null 2>&1

# Fija BioEstatR en el dock (Ubuntu y demas escritorios GNOME), si aun no esta.
if command -v gsettings >/dev/null 2>&1 && gsettings get org.gnome.shell favorite-apps >/dev/null 2>&1; then
  FAVORITOS="$(gsettings get org.gnome.shell favorite-apps)"
  case "$FAVORITOS" in
    *bioestatr.desktop*) ;;
    "@as []"|"[]") gsettings set org.gnome.shell favorite-apps "['bioestatr.desktop']" ;;
    *) gsettings set org.gnome.shell favorite-apps "${FAVORITOS%]}, 'bioestatr.desktop']" ;;
  esac
  echo "BioEstatR queda fijado en el dock."
fi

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
