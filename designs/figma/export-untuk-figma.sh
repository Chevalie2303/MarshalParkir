#!/usr/bin/env bash
# Ekspor ulang desain QParkir dari FigCraft ke format yang bisa dibuka di Figma.
#
# Pakai:
#   ./designs/figma/export-untuk-figma.sh
#
# Hasil di designs/figma/:
#   qparkir-app.fig          -> coba File ▸ Import di Figma (eksperimental, bisa ditolak)
#   svg/*.svg                -> drag & drop ke Figma (jalur paling andal; teks tetap <text>)
#   qparkir-tokens.dtcg.json -> impor via plugin "Tokens Studio" di Figma
#   qparkir-tokens.dart      -> konstanta tema untuk Flutter
#
# Butuh: figcraft-cli (FIGCRAFT_CLI, default ~/.local/bin/figcraft-cli).
# SVG di sini dihasilkan lewat MCP FigCraft (export dengan svgOutlineText:false) karena
# `figcraft-cli export --format svg` meng-outline teks sehingga tidak bisa diedit di Figma.

set -euo pipefail

CLI="${FIGCRAFT_CLI:-$HOME/.local/bin/figcraft-cli}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
SRC="$ROOT/designs/qparkir-app.figcraft"
OUT="$ROOT/designs/figma"

mkdir -p "$OUT/scripts"

echo "→ .fig (eksperimental)"
"$CLI" convert "$SRC" "$OUT/qparkir-app.fig" || echo "  gagal; pakai jalur SVG saja"

# Figma memakai thumbnail.png di dalam arsip .fig sebagai preview di file browser.
if [ -f "$OUT/qparkir-app.fig" ]; then
  python3 - "$OUT/qparkir-app.fig" "$ROOT/designs/exports/02-beranda.png" <<'PY'
import sys, zipfile, os
fig, thumb = sys.argv[1], sys.argv[2]
if os.path.exists(thumb):
    z = zipfile.ZipFile(fig)
    entries = {n: z.read(n) for n in z.namelist()}
    z.close()
    with zipfile.ZipFile(fig, "w", zipfile.ZIP_DEFLATED) as w:
        for n, data in entries.items():
            w.writestr(n, data)
        w.write(thumb, "thumbnail.png")
PY
fi

echo "→ token: DTCG (Tokens Studio) + konstanta Dart"
cat > "$OUT/scripts/tokens.json" <<'JSON'
[
  {"command":"variable.export","params":{"format":"dtcg","path":"designs/figma/qparkir-tokens.dtcg.json"}},
  {"command":"variable.export","params":{"format":"dart","path":"designs/figma/qparkir-tokens.dart"}}
]
JSON
"$CLI" run "$OUT/scripts/tokens.json" --in "$SRC" >/dev/null

echo "Selesai. Buka $OUT"
echo
echo "Untuk memperbarui SVG (teks tetap bisa diedit), jalankan dari sesi MCP FigCraft:"
echo '  export({ ids:[...], format:"svg", svgOutlineText:false, path:"designs/figma/svg/<nama>.svg" })'
