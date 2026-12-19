#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
export LD_LIBRARY_PATH="/nix/store/8m7dc8jxfsw2b3drl98hh4nj6nda5nyl-libsecret-0.21.8.2/lib:${LD_LIBRARY_PATH:-}"
SPLICE="/home/tei/projects/twilio/ios/tools/splice"
IPA="$ROOT/dist/Pairread.ipa"

if [[ ! -x "$SPLICE" ]]; then
  echo "missing splice binary at $SPLICE" >&2
  exit 1
fi
if [[ ! -f "$IPA" ]]; then
  echo "missing IPA at $IPA — download from GitHub Actions first" >&2
  exit 1
fi

if ! idevice_id -l | grep -q .; then
  echo "No iPhone connected over USB. Plug it in, unlock it, and trust this computer." >&2
  exit 1
fi

echo "Device: $(idevice_id -l | head -1)"
echo "Developer Mode: $(idevicedevmodectl list 2>/dev/null | tail -n +1 || true)"
echo
echo "If Developer Mode is disabled: iPhone → Settings → Privacy & Security → Developer Mode → On, then reboot."
echo

if [[ -n "${APPLE_ID:-}" && -n "${APPLE_PASSWORD:-}" ]]; then
  "$SPLICE" login --apple-id "$APPLE_ID" --password "$APPLE_PASSWORD" || true
else
  echo "Log in to your Apple ID (free account is fine; 2FA code will be requested):"
  "$SPLICE" login
fi

"$SPLICE" install "$IPA"
echo
echo "On the iPhone: Settings → General → VPN & Device Management → trust the developer,"
echo "then open Pairread from the home screen."
