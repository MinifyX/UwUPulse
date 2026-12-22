#!/usr/bin/env bash
# Signing setup for .github/workflows/testflight.yml, on a GitHub macOS runner.
# Follows UwUMail's scripts/apple-ci.sh.
#
#   ci-signing.sh xcode      Picks the newest released Xcode, at least 27: App Store Connect
#                            only takes builds made with the current SDK (ITMS-90725).
#   ci-signing.sh install    A keychain of this job's own with the certificate from
#                            APPLE_DISTRIBUTION_P12 (base64, password APPLE_P12_PASSWORD), the
#                            App Store Connect key from APPLE_ASC_KEY_P8 as a file, and the
#                            provisioning profiles (asc-profiles.mjs).
#   ci-signing.sh cleanup    Removes all of it, however the job ended.
set -euo pipefail

: "${RUNNER_TEMP:?runs on a GitHub runner}"
: "${GITHUB_ENV:?runs on a GitHub runner}"
here="$(cd "$(dirname "$0")" && pwd)"
keychain="$RUNNER_TEMP/uwupulse-signing.keychain-db"
keys="$RUNNER_TEMP/private_keys"
profiles="$HOME/Library/Developer/Xcode/UserData/Provisioning Profiles"

case "${1:-}" in
xcode)
  app="$(find /Applications -maxdepth 1 -name 'Xcode_*.app' | grep -E '/Xcode_[0-9.]+\.app$' | sort -V | tail -1)"
  [ -n "$app" ] || { echo "::error::No Xcode in /Applications"; exit 1; }
  export DEVELOPER_DIR="$app/Contents/Developer"
  echo "DEVELOPER_DIR=$DEVELOPER_DIR" >>"$GITHUB_ENV"
  xcodebuild -version
  major="$(xcodebuild -version | awk 'NR == 1 { split($2, v, "."); print v[1] }')"
  [ "$major" -ge 27 ] || { echo "::error::Xcode $major is too old for App Store Connect (ITMS-90725)"; exit 1; }
  ;;
install)
  for name in APPLE_DISTRIBUTION_P12 APPLE_P12_PASSWORD APPLE_ASC_KEY_P8 ASC_KEY_ID ASC_ISSUER_ID; do
    [ -n "${!name:-}" ] || { echo "::error::The repository secret behind $name is missing (docs/app-store.md)"; exit 1; }
  done
  password="$(openssl rand -hex 24)"
  security create-keychain -p "$password" "$keychain"
  security set-keychain-settings -lut 7200 "$keychain"
  security unlock-keychain -p "$password" "$keychain"
  curl -fsSL --retry 3 -o "$RUNNER_TEMP/wwdr.cer" https://www.apple.com/certificateauthority/AppleWWDRCAG3.cer
  security import "$RUNNER_TEMP/wwdr.cer" -k "$keychain" >/dev/null || true
  printf '%s' "$APPLE_DISTRIBUTION_P12" | base64 --decode >"$RUNNER_TEMP/certificate.p12"
  # The secret may carry a trailing newline from how it was pasted.
  security import "$RUNNER_TEMP/certificate.p12" -k "$keychain" \
    -P "$(printf '%s' "$APPLE_P12_PASSWORD" | tr -d '\r\n')" -T /usr/bin/codesign -T /usr/bin/security >/dev/null
  rm -f "$RUNNER_TEMP/certificate.p12"
  security set-key-partition-list -S apple-tool:,apple:,codesign: -s -k "$password" "$keychain" >/dev/null
  # shellcheck disable=SC2046 # the existing keychains, one word each
  security list-keychains -d user -s "$keychain" $(security list-keychains -d user | tr -d '"')
  security find-certificate -c "Apple Distribution: " -p "$keychain" >"$RUNNER_TEMP/distribution.pem"

  mkdir -p "$keys" "$profiles"
  chmod 700 "$keys"
  export ASC_KEY_PATH="$keys/AuthKey_$ASC_KEY_ID.p8"
  printf '%s\n' "$APPLE_ASC_KEY_P8" >"$ASC_KEY_PATH"
  chmod 600 "$ASC_KEY_PATH"
  echo "ASC_KEY_PATH=$ASC_KEY_PATH" >>"$GITHUB_ENV"
  node "$here/asc-profiles.mjs" "$RUNNER_TEMP/distribution.pem" "$profiles"
  ;;
cleanup)
  security delete-keychain "$keychain" 2>/dev/null || true
  rm -rf "$keys" "$RUNNER_TEMP/distribution.pem" "$RUNNER_TEMP/wwdr.cer" "$RUNNER_TEMP/certificate.p12"
  ;;
*)
  echo "Usage: ci-signing.sh xcode | install | cleanup" >&2
  exit 2
  ;;
esac
