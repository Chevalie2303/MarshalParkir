#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Jalankan QParkir dengan kredensial Supabase dari file .env
# ---------------------------------------------------------------------------
# Pemakaian:
#   ./scripts/run_dev.sh              # otomatis pilih perangkat
#   ./scripts/run_dev.sh chrome       # paksa web
#   ./scripts/run_dev.sh emulator-5554
# ---------------------------------------------------------------------------
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if [[ ! -f .env ]]; then
  echo "❌ File .env tidak ditemukan. Salin .env.example menjadi .env lalu isi." >&2
  exit 1
fi

# Muat .env (abaikan komentar & baris kosong)
set -a
# shellcheck disable=SC1091
source .env
set +a

if [[ -z "${SUPABASE_URL:-}" || -z "${SUPABASE_PUBLISHABLE_KEY:-}" ]]; then
  echo "❌ SUPABASE_URL / SUPABASE_PUBLISHABLE_KEY kosong di .env" >&2
  exit 1
fi

DEVICE="${1:-}"

echo "🔌 Supabase : $SUPABASE_URL"
[[ -n "$DEVICE" ]] && echo "📱 Perangkat: $DEVICE"

if [[ -n "$DEVICE" ]]; then
  exec flutter run -d "$DEVICE" \
    --dart-define=SUPABASE_URL="$SUPABASE_URL" \
    --dart-define=SUPABASE_PUBLISHABLE_KEY="$SUPABASE_PUBLISHABLE_KEY"
else
  exec flutter run \
    --dart-define=SUPABASE_URL="$SUPABASE_URL" \
    --dart-define=SUPABASE_PUBLISHABLE_KEY="$SUPABASE_PUBLISHABLE_KEY"
fi
