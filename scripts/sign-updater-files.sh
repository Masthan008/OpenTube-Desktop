#!/usr/bin/env bash
# Signs the files a plan lists ("<version>\t<file>" per line), binding each
# signature to the version its updater manifest announces. Uses only the
# Tauri CLI installed from .github/signing.
# Usage: sign-updater-files.sh <folder> <plan>
# Env: TAURI_SIGNING_PRIVATE_KEY or TAURI_SIGNING_PRIVATE_KEY_PATH, and
#      TAURI_SIGNING_PRIVATE_KEY_PASSWORD
set -euo pipefail

folder="$1"
plan="$2"
tauri=".github/signing/node_modules/.bin/tauri"

if [[ -n "${TAURI_SIGNING_PRIVATE_KEY:-}" ]]; then
  TAURI_SIGNING_PRIVATE_KEY="$(printf '%s' "$TAURI_SIGNING_PRIVATE_KEY" | tr -d '\r' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
  export TAURI_SIGNING_PRIVATE_KEY
fi

if [[ -z "${TAURI_SIGNING_PRIVATE_KEY:-}${TAURI_SIGNING_PRIVATE_KEY_PATH:-}" ]]; then
  echo "::error::No updater signing key in this job's environment. Set TAURI_SIGNING_PRIVATE_KEY and TAURI_SIGNING_PRIVATE_KEY_PASSWORD in GitHub Secrets." >&2
  exit 1
fi

if [[ -n "${TAURI_SIGNING_PRIVATE_KEY_PASSWORD:-}" ]]; then
  TAURI_SIGNING_PRIVATE_KEY_PASSWORD="$(printf '%s' "$TAURI_SIGNING_PRIVATE_KEY_PASSWORD" | tr -d '\r')"
  export TAURI_SIGNING_PRIVATE_KEY_PASSWORD
fi

pw_set="no"
if [[ -n "${TAURI_SIGNING_PRIVATE_KEY_PASSWORD:-}" ]]; then
  pw_set="yes"
fi

count=0
while IFS=$'\t' read -r version file; do
  # The CLI also prints the signature; the .sig file is what's kept.
  if ! err_out="$("$tauri" signer sign --app-version "$version" "$folder/$file" 2>&1 >/dev/null)"; then
    err_summary="$(printf '%s' "$err_out" | tr '\r\n' ' ' | sed 's/  */ /g;s/^ //;s/ $//')"
    echo "::error::Failed to sign $file ($version) [password_set=$pw_set]: $err_summary" >&2
    exit 1
  fi
  echo "signed $file for $version"
  count=$((count + 1))
done <"$plan"

if [[ "$count" -eq 0 ]]; then
  echo "the signing plan lists no files" >&2
  exit 1
fi
