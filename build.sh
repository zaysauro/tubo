#!/bin/zsh
# Compila o Tubo e monta dist/Tubo.app. Use --install pra copiar pra /Applications.
set -euo pipefail
cd "$(dirname "$0")"

if command -v python3 >/dev/null 2>&1; then
  echo "▸ Gerando InjectionAssets.swift a partir de shared/…"
  python3 Tools/gen-injection.py
fi

echo "▸ Compilando (release)…"
swift build -c release 2>&1 | grep -Ev '^\s*$' | tail -n 3

APP="dist/Tubo.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp ".build/release/Tubo" "$APP/Contents/MacOS/Tubo"
cp "Info.plist" "$APP/Contents/Info.plist"
printf 'APPL????' > "$APP/Contents/PkgInfo"

if [[ ! -f dist/AppIcon.icns ]]; then
  echo "▸ Gerando ícone…"
  swift Tools/makeicon.swift dist/AppIcon.icns
fi
cp dist/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"

echo "▸ Assinando (ad hoc)…"
codesign --force --deep --sign - "$APP" 2>/dev/null

if [[ "${1:-}" == "--install" ]]; then
  echo "▸ Instalando em /Applications…"
  rm -rf "/Applications/Tubo.app"
  cp -R "$APP" "/Applications/Tubo.app"
  echo "✓ Instalado: /Applications/Tubo.app"
else
  echo "✓ Pronto: $APP   (abra com: open $APP)"
fi
