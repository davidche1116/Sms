#!/usr/bin/env bash
# Fail unless a release APK is signed with the 1.9.0 certificate and its
# versionCode matches pubspec.yaml and is newer than 1.10.0 (261201).
set -euo pipefail

if [ "$#" -lt 1 ]; then
  echo "usage: $0 <apk> [more.apk...]" >&2
  exit 2
fi

EXPECTED_CERT="172fa47b456bfc4667320ae6d87b33c8791b8b2ade48b412dbd5005525909ce3"
MIN_VERSION_CODE=261201

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PUBSPEC="$ROOT/pubspec.yaml"
version_line="$(tr -d '\r' < "$PUBSPEC" | sed -n 's/^version:[[:space:]]*//p' | head -1)"
expected_name="${version_line%%+*}"
expected_code="${version_line#*+}"
expected_code="${expected_code%%[^0-9]*}"
if [ -z "$expected_name" ] || [ -z "$expected_code" ]; then
  echo "Could not parse version from $PUBSPEC (got '$version_line')" >&2
  exit 1
fi
if [ "$expected_code" -le "$MIN_VERSION_CODE" ]; then
  echo "pubspec versionCode $expected_code is not higher than $MIN_VERSION_CODE" >&2
  exit 1
fi

find_tool() {
  local name="$1"
  local sdk="${ANDROID_SDK_ROOT:-${ANDROID_HOME:-}}"
  local candidate=""
  if [ -n "$sdk" ] && [ -d "$sdk/build-tools" ]; then
    candidate="$(find "$sdk/build-tools" -type f -name "$name" | sort | tail -1)"
  fi
  if [ -z "$candidate" ] && [ -d /usr/local/lib/android/sdk/build-tools ]; then
    candidate="$(find /usr/local/lib/android/sdk/build-tools -type f -name "$name" | sort | tail -1)"
  fi
  if [ -z "$candidate" ]; then
    candidate="$(command -v "$name" || true)"
  fi
  if [ -z "$candidate" ]; then
    echo "Missing $name (set ANDROID_SDK_ROOT)" >&2
    exit 1
  fi
  printf '%s\n' "$candidate"
}

APKSIGNER="$(find_tool apksigner)"
AAPT="$(find_tool aapt)"

fail=0
for apk in "$@"; do
  echo "== $apk"
  certs="$("$APKSIGNER" verify --print-certs "$apk" 2>&1)" || {
    echo "$certs" >&2
    echo "apksigner verify failed: $apk" >&2
    fail=1
    continue
  }
  digest="$(printf '%s\n' "$certs" | sed -n 's/.*certificate SHA-256 digest: *//p' | head -1 | tr -d '[:space:]' | tr '[:upper:]' '[:lower:]')"
  if [ "$digest" != "$EXPECTED_CERT" ]; then
    echo "Certificate mismatch for $apk" >&2
    echo "  expected $EXPECTED_CERT" >&2
    echo "  actual   ${digest:-<none>}" >&2
    printf '%s\n' "$certs" >&2
    fail=1
  else
    echo "cert SHA-256 ok"
  fi

  badging="$("$AAPT" dump badging "$apk")"
  code="$(printf '%s\n' "$badging" | sed -n "s/.*versionCode='\([0-9]*\)'.*/\1/p" | head -1)"
  name="$(printf '%s\n' "$badging" | sed -n "s/.*versionName='\([^']*\)'.*/\1/p" | head -1)"
  if [ "$code" != "$expected_code" ] || [ "$name" != "$expected_name" ]; then
    echo "Version mismatch for $apk: apk=$name+$code pubspec=$expected_name+$expected_code" >&2
    fail=1
  else
    echo "version $name ($code) ok"
  fi
done

exit "$fail"
