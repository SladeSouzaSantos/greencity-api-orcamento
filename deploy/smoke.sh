#!/usr/bin/env bash
set -euo pipefail
base=${1:?URL base}
host=${2:?Host}
dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
curl --noproxy '*' -fsS --connect-timeout 5 --max-time 20 -H "Host: $host" "$base/up" >/dev/null
# A successful welcome page is not sufficient: generate a synthetic PDF.
curl --noproxy '*' -fsS --connect-timeout 5 --max-time 90 -H "Host: $host" -H 'Content-Type: application/json' -H 'Accept: application/json' \
    --data-binary "@$dir/payload.smoke.json" -D "$tmp/headers" -o "$tmp/proposta.pdf" "$base/api/gerar-orcamento"
grep -iq '^content-type: application/pdf' "$tmp/headers"
test "$(head -c 5 "$tmp/proposta.pdf")" = '%PDF-'
test "$(wc -c < "$tmp/proposta.pdf")" -gt 1000
echo "Orcamento PDF smoke passed (synthetic data)"
