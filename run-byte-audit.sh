#!/usr/bin/env bash
set -euo pipefail

if [[ "${1:-}" != "install" ]]; then
  echo "usage: run-byte-audit.sh install" >&2
  exit 64
fi

manifest="$GITHUB_ACTION_PATH/engine-manifest.json"
if [[ ! -f "$manifest" ]]; then
  echo "ByteAudit engine manifest is missing." >&2
  exit 1
fi

readarray -t engine < <(python3 - "$manifest" <<'PY'
import json
import sys

payload = json.load(open(sys.argv[1], encoding="utf-8"))
for key in ("version", "url", "sha256"):
    value = str(payload.get(key) or "")
    if not value or value.startswith("__BYTEAUDIT_"):
        raise SystemExit(f"unpublished ByteAudit engine manifest field: {key}")
    print(value)
PY
)

version="${engine[0]}"
url="${engine[1]}"
expected_sha="${engine[2]}"
install_dir="$RUNNER_TEMP/byteaudit-engine/$version"
binary="$install_dir/byteaudit"
mkdir -p "$install_dir"

if [[ ! -x "$binary" ]] || [[ "$(sha256sum "$binary" | awk '{print $1}')" != "$expected_sha" ]]; then
  temp="$install_dir/byteaudit.download"
  rm -f "$temp"
  curl --fail --location --retry 3 --proto '=https' --tlsv1.2 "$url" --output "$temp"
  actual_sha="$(sha256sum "$temp" | awk '{print $1}')"
  if [[ "$actual_sha" != "$expected_sha" ]]; then
    echo "ByteAudit engine checksum mismatch." >&2
    rm -f "$temp"
    exit 1
  fi
  chmod 0755 "$temp"
  mv "$temp" "$binary"
fi

"$binary" --help >/dev/null
echo "binary=$binary" >> "$GITHUB_OUTPUT"
echo "version=$version" >> "$GITHUB_OUTPUT"
