#!/usr/bin/env bash
# Buduje wersję do przeglądarki na itch.io: build/web/ (index.html, .wasm, .pck...) i paczkę do wgrania
# build/WatraMobile-web.zip (index.html w głównym folderze paczki - tego wymaga itch.io).
# Wariant bez wielu wątków (variant/thread_support=false): działa na itch.io bez włączania SharedArrayBuffer.
# Szablony Godota do przeglądarki (web_nothreads_release.zip) pobiera z archiwum szablonów, jeśli ich nie ma.
# Użycie: tools/build_web.sh
set -euo pipefail

project="$(cd "$(dirname "$0")/.." && pwd)"
version="4.7.2"
templates="$HOME/.local/share/godot/export_templates/$version.stable"

if [[ ! -f "$templates/web_nothreads_release.zip" ]]; then
    echo "Pobieranie szablonu przeglądarki dla Godota $version..."
    mkdir -p "$templates"
    (cd "$templates" && python3 "$project/tools/android/remote_unzip.py" \
        "https://github.com/godotengine/godot/releases/download/$version-stable/Godot_v$version-stable_export_templates.tpz" \
        version.txt web_nothreads_release.zip)
fi

cd "$project"
godot --headless --path . --import >/dev/null 2>&1 || true
rm -rf build/web build/WatraMobile-web.zip
mkdir -p build/web
godot --headless --path . --export-release "Web - itch.io" build/web/index.html 2>&1 | grep -vE "^$|ALSA|leaked" || true
[[ -f build/web/index.html ]] || { echo "Eksport się nie udał"; exit 1; }
(cd build/web && zip -q -r ../WatraMobile-web.zip .)
echo "Gotowe: build/WatraMobile-web.zip ($(du -h build/WatraMobile-web.zip | cut -f1))"
ls -la build/web
