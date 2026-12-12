#!/bin/bash
# Instalador de BioEstatR para macOS sin avisos de seguridad.
# Uso (en Terminal):
#   curl -fsSL https://migariane.github.io/BioEstatR_Desktop_App/instalar-mac.sh | bash
#
# Todo se descarga con curl, por lo que macOS no marca los archivos como
# "descargados de internet" y la app BioEstatR se abre sin bloqueos.

set -e
export LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8

REPO_ZIP="https://github.com/migariane/BioEstatR_Desktop_App/archive/refs/heads/main.zip"
DESTINO="$HOME/Library/Application Support/BioEstatR"
APP="$HOME/Applications/BioEstatR.app"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo
echo "BioEstatR · Estadistica sin programar · Universidad de Granada"
echo

# 1. R: si no esta, se instala el paquete oficial de CRAN (firmado por Apple).
buscar_r() {
  for r in "$(command -v Rscript 2>/dev/null)" /Library/Frameworks/R.framework/Resources/bin/Rscript \
           /opt/homebrew/bin/Rscript /usr/local/bin/Rscript; do
    [ -n "$r" ] && [ -x "$r" ] && { echo "$r"; return; }
  done
}

if [ -z "$(buscar_r)" ]; then
  if [ "$(uname -m)" = "arm64" ]; then CARPETA="big-sur-arm64"; ARQ="arm64"; else CARPETA="big-sur-x86_64"; ARQ="x86_64"; fi
  BASE="https://cloud.r-project.org/bin/macosx/$CARPETA/base"
  # R 4.5: la version para la que estan probados los paquetes de BioEstatR.
  LISTA="$(curl -fsSL "$BASE/" | grep -o "R-[0-9][0-9.]*-$ARQ\.pkg" | sort -uV)"
  PKG="$(echo "$LISTA" | grep "^R-4\.5\." | tail -1)"
  [ -z "$PKG" ] && PKG="$(echo "$LISTA" | tail -1)"
  if [ -z "$PKG" ]; then
    echo "No se pudo localizar el instalador de R. Descargalo de https://cloud.r-project.org y vuelve a ejecutar este comando."
    exit 1
  fi
  echo "[1/3] Instalando R ($PKG). macOS te pedira la contrasena de tu ordenador;"
  echo "      al escribirla no se ve nada en pantalla, es normal."
  curl -fL --progress-bar -o "$TMP/$PKG" "$BASE/$PKG"
  sudo installer -pkg "$TMP/$PKG" -target /
else
  echo "[1/3] R ya esta instalado."
fi

# 2. Descarga de BioEstatR.
echo "[2/3] Descargando BioEstatR..."
curl -fsSL -o "$TMP/bioestatr.zip" "$REPO_ZIP"
ditto -x -k "$TMP/bioestatr.zip" "$TMP"
rm -rf "$DESTINO"
mkdir -p "$(dirname "$DESTINO")"
mv "$TMP/BioEstatR_Desktop_App-main" "$DESTINO"
chmod +x "$DESTINO/instaladores/Mac/instalar-bioestatr.command"

# 3. App BioEstatR en Aplicaciones, con su icono.
echo "[3/3] Creando la app BioEstatR y su acceso directo en el escritorio..."
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$DESTINO/instaladores/iconos/bioestatr.icns" "$APP/Contents/Resources/bioestatr.icns"
cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>BioEstatR</string>
  <key>CFBundleDisplayName</key><string>BioEstatR</string>
  <key>CFBundleIdentifier</key><string>es.ugr.bioestatr</string>
  <key>CFBundleVersion</key><string>1.0.0</string>
  <key>CFBundleShortVersionString</key><string>1.0.0</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleExecutable</key><string>BioEstatR</string>
  <key>CFBundleIconFile</key><string>bioestatr</string>
  <key>LSMinimumSystemVersion</key><string>10.13</string>
</dict>
</plist>
PLIST
cat > "$APP/Contents/MacOS/BioEstatR" <<'LAUNCH'
#!/bin/bash
open -a Terminal "$HOME/Library/Application Support/BioEstatR/instaladores/Mac/instalar-bioestatr.command"
LAUNCH
chmod +x "$APP/Contents/MacOS/BioEstatR"
codesign --force --deep -s - "$APP" >/dev/null 2>&1 || true
touch "$APP"

# Acceso directo en el escritorio, con el icono de BioEstatR.
ESCRITORIO="$HOME/Desktop"
if [ -d "$ESCRITORIO" ]; then
  rm -f "$ESCRITORIO/BioEstatR"
  ln -s "$APP" "$ESCRITORIO/BioEstatR"
fi

echo
echo "Listo. BioEstatR esta en el escritorio, en Aplicaciones y en Launchpad."
echo "Ahora se abre por primera vez; tardara unos minutos en instalar los paquetes."
echo
"$DESTINO/instaladores/Mac/instalar-bioestatr.command"
