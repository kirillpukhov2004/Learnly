#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKSPACE="$ROOT_DIR/Learnly.xcworkspace"

SCHEME="Learnly"
TARGET_TYPE=""
DEVICE_ID="${DEVICE_ID:-}"
DEVELOPMENT_TEAM="${DEVELOPMENT_TEAM:-}"
DO_INSTALL=false
DO_GENERATE=false
DO_CLEAN=false
ATTACH_CONSOLE=false

usage() {
  cat <<'EOF'
Usage: ./scripts/run.sh [options]

Build, install, and launch a Learnly app scheme on a physical iOS device or
iOS Simulator using Tuist + xcodebuild + devicectl/simctl (no Xcode.app needed).

Options:
  -s, --scheme <name>   Xcode scheme to build & run (default: Learnly)
                        Examples: Learnly, AuthExample, CatalogExample, ProfileExample
      --physical        Run on a physical iOS device (skips target type prompt)
      --simulator       Run on an iOS Simulator (skips target type prompt)
  -d, --device <udid>   Device/Simulator UDID (prompts to choose if omitted)
  -t, --team <id>       Apple Development Team ID for physical devices (prompts if omitted)
  -g, --generate        Run `tuist generate --no-open` before building
  -i, --install         Run `tuist install` and `tuist generate --no-open` before building
  -c, --console         Attach stdout/stderr console after launching the app
      --clean           Remove derived data (.build/device or .build/simulator) before building
  -h, --help            Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -s|--scheme)
      SCHEME="${2:?Missing value for $1}"
      shift 2
      ;;
    --physical)
      TARGET_TYPE="physical"
      shift
      ;;
    --simulator)
      TARGET_TYPE="simulator"
      shift
      ;;
    -d|--device)
      DEVICE_ID="${2:?Missing value for $1}"
      shift 2
      ;;
    -t|--team)
      DEVELOPMENT_TEAM="${2:?Missing value for $1}"
      shift 2
      ;;
    -g|--generate)
      DO_GENERATE=true
      shift
      ;;
    -i|--install)
      DO_INSTALL=true
      DO_GENERATE=true
      shift
      ;;
    -c|--console)
      ATTACH_CONSOLE=true
      shift
      ;;
    --clean)
      DO_CLEAN=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

cd "$ROOT_DIR"

# 1. Tuist setup (auto-generate if workspace is missing)
if [[ "$DO_INSTALL" == true ]]; then
  echo "==> tuist install"
  tuist install
fi

if [[ "$DO_GENERATE" == true || ! -d "$WORKSPACE" ]]; then
  echo "==> tuist generate --no-open"
  tuist generate --no-open
fi

# 2. Choose target type (physical device vs simulator)
if [[ -z "$TARGET_TYPE" ]]; then
  if [[ -n "$DEVICE_ID" ]]; then
    if xcrun simctl list devices available -j | grep -q "\"$DEVICE_ID\""; then
      TARGET_TYPE="simulator"
    else
      TARGET_TYPE="physical"
    fi
  else
    echo "==> Choose target:"
    echo "  1) Physical device"
    echo "  2) Simulator"
    while true; do
      read -r -p "Select target [1]: " choice
      choice="${choice:-1}"
      case "$choice" in
        1) TARGET_TYPE="physical"; break ;;
        2) TARGET_TYPE="simulator"; break ;;
        *) echo "Please enter 1 or 2." ;;
      esac
    done
  fi
fi

# 3. Select device or simulator
if [[ "$TARGET_TYPE" == "physical" ]]; then
  DERIVED_DATA="$ROOT_DIR/.build/device"
  DESTINATION_PLATFORM="iOS"

  if [[ -z "$DEVICE_ID" ]]; then
    echo "==> Searching for connected iOS devices..."
    TMP_JSON="$(mktemp /tmp/devicectl-devices.XXXXXX.json)"
    trap 'rm -f "$TMP_JSON"' EXIT

    xcrun devicectl list devices --json-output "$TMP_JSON" >/dev/null
    DEVICE_LINES=()
    while IFS= read -r line; do
      [[ -n "$line" ]] && DEVICE_LINES+=("$line")
    done < <(python3 - "$TMP_JSON" <<'PY'
import json, sys

with open(sys.argv[1]) as f:
    devices = json.load(f).get("result", {}).get("devices", [])

candidates = []
for d in devices:
    hp = d.get("hardwareProperties", {})
    cp = d.get("connectionProperties", {})
    dp = d.get("deviceProperties", {})
    if (
        hp.get("reality") == "physical"
        and hp.get("platform") == "iOS"
        and cp.get("pairingState") == "paired"
        and cp.get("tunnelState") != "unavailable"
        and hp.get("udid")
    ):
        transport = cp.get("transportType") or "unknown"
        priority = 0 if transport == "wired" else 1
        name = dp.get("name", "iOS Device")
        model = hp.get("marketingName") or hp.get("productType") or "iOS"
        candidates.append((priority, name, hp["udid"], model, transport))

candidates.sort()
for _, name, udid, model, transport in candidates:
    print(f"{udid}\t{name} — {model} [{transport}] ({udid})")
PY
)

    if [[ ${#DEVICE_LINES[@]} -eq 0 ]]; then
      echo "Error: No available physical iOS device found. Connect your iPhone and unlock it." >&2
      echo "Tip: run 'xcrun devicectl list devices' to inspect devices, or pass --device <UDID>." >&2
      exit 1
    fi

    echo "==> Found iOS devices:"
    for i in "${!DEVICE_LINES[@]}"; do
      echo "  $((i + 1))) ${DEVICE_LINES[$i]#*$'\t'}"
    done

    while true; do
      read -r -p "Select device [1]: " choice
      choice="${choice:-1}"
      if [[ "$choice" =~ ^[0-9]+$ ]] && (( choice >= 1 && choice <= ${#DEVICE_LINES[@]} )); then
        selected="${DEVICE_LINES[$((choice - 1))]}"
        DEVICE_ID="${selected%%$'\t'*}"
        echo "    Using device: ${selected#*$'\t'}"
        break
      fi
      echo "Please enter a number between 1 and ${#DEVICE_LINES[@]}."
    done
  fi
else
  DERIVED_DATA="$ROOT_DIR/.build/simulator"
  DESTINATION_PLATFORM="iOS Simulator"

  if [[ -z "$DEVICE_ID" ]]; then
    echo "==> Searching for available iOS Simulators..."
    SIM_LINES=()
    while IFS= read -r line; do
      [[ -n "$line" ]] && SIM_LINES+=("$line")
    done < <(python3 - <<'PY'
import json, subprocess

data = json.loads(
    subprocess.check_output(["xcrun", "simctl", "list", "devices", "available", "-j"], text=True)
)
sims = []
for runtime, devices in data.get("devices", {}).items():
    if "SimRuntime.iOS-" not in runtime:
        continue
    os_ver = "iOS " + runtime.split("SimRuntime.iOS-", 1)[1].replace("-", ".")
    for d in devices:
        if d.get("isAvailable"):
            state = d.get("state", "Shutdown")
            priority = 0 if state == "Booted" else 1
            sims.append((priority, d["name"], os_ver, state, d["udid"]))

sims.sort()
for _, name, os_ver, state, udid in sims:
    print(f"{udid}\t{name} — {os_ver} [{state}] ({udid})")
PY
)

    if [[ ${#SIM_LINES[@]} -eq 0 ]]; then
      echo "Error: No available iOS Simulators found." >&2
      echo "Tip: install an iOS Simulator runtime in Xcode or run 'xcrun simctl list devices'." >&2
      exit 1
    fi

    echo "==> Found iOS Simulators:"
    for i in "${!SIM_LINES[@]}"; do
      echo "  $((i + 1))) ${SIM_LINES[$i]#*$'\t'}"
    done

    while true; do
      read -r -p "Select simulator [1]: " choice
      choice="${choice:-1}"
      if [[ "$choice" =~ ^[0-9]+$ ]] && (( choice >= 1 && choice <= ${#SIM_LINES[@]} )); then
        selected="${SIM_LINES[$((choice - 1))]}"
        DEVICE_ID="${selected%%$'\t'*}"
        echo "    Using simulator: ${selected#*$'\t'}"
        break
      fi
      echo "Please enter a number between 1 and ${#SIM_LINES[@]}."
    done
  fi
fi

if [[ "$DO_CLEAN" == true ]]; then
  echo "==> Cleaning $DERIVED_DATA"
  rm -rf "$DERIVED_DATA"
fi

# 4. Select Apple Development team (physical device only)
if [[ "$TARGET_TYPE" == "physical" && -z "$DEVELOPMENT_TEAM" ]]; then
  echo "==> Searching for Apple Development teams..."
  TEAM_LINES=()
  while IFS= read -r line; do
    [[ -n "$line" ]] && TEAM_LINES+=("$line")
  done < <(python3 - <<'PY'
import re, subprocess

valid_hashes = set(
    re.findall(
        r"\b([0-9A-Fa-f]{40})\b",
        subprocess.check_output(
            ["security", "find-identity", "-v", "-p", "codesigning"],
            stderr=subprocess.DEVNULL,
            text=True,
        ),
    )
)

try:
    pem_data = subprocess.check_output(
        ["security", "find-certificate", "-a", "-c", "Apple Development:", "-p"],
        stderr=subprocess.DEVNULL,
        text=True,
    )
except subprocess.CalledProcessError:
    pem_data = ""

certs = re.findall(
    r"-----BEGIN CERTIFICATE-----.*?-----END CERTIFICATE-----", pem_data, re.S
)

valid_teams = {}
all_teams = {}
for cert in certs:
    out = subprocess.check_output(
        ["openssl", "x509", "-noout", "-fingerprint", "-sha1", "-subject", "-nameopt", "RFC2253"],
        input=cert,
        stderr=subprocess.DEVNULL,
        text=True,
    )
    fp_match = re.search(r"Fingerprint=([0-9A-Fa-f:]+)", out)
    ou_match = re.search(r"OU=([^,\n]+)", out)
    cn_match = re.search(r"CN=([^,\n]+)", out)
    if not ou_match:
        continue
    team_id = ou_match.group(1)
    label = cn_match.group(1) if cn_match else team_id
    all_teams.setdefault(team_id, label)
    if fp_match:
        sha1 = fp_match.group(1).replace(":", "").upper()
        if sha1 in valid_hashes:
            valid_teams.setdefault(team_id, label)

teams = valid_teams if valid_teams else all_teams
for team_id, label in teams.items():
    print(f"{team_id}\t{team_id} — {label}")
PY
)

  if [[ ${#TEAM_LINES[@]} -gt 0 ]]; then
    echo "==> Found Apple Development teams:"
    for i in "${!TEAM_LINES[@]}"; do
      echo "  $((i + 1))) ${TEAM_LINES[$i]#*$'\t'}"
    done

    while true; do
      read -r -p "Select development team [1]: " choice
      choice="${choice:-1}"
      if [[ "$choice" =~ ^[0-9]+$ ]] && (( choice >= 1 && choice <= ${#TEAM_LINES[@]} )); then
        selected="${TEAM_LINES[$((choice - 1))]}"
        DEVELOPMENT_TEAM="${selected%%$'\t'*}"
        echo "    Using development team: ${selected#*$'\t'}"
        break
      fi
      echo "Please enter a number between 1 and ${#TEAM_LINES[@]}."
    done
  fi
fi

# 5. Build
DESTINATION="platform=$DESTINATION_PLATFORM,id=$DEVICE_ID"
echo "==> Building scheme '$SCHEME' for $DESTINATION_PLATFORM ($DEVICE_ID)..."
XCODEBUILD_ARGS=(
  -workspace "$WORKSPACE"
  -scheme "$SCHEME"
  -configuration Debug
  -destination "$DESTINATION"
  -derivedDataPath "$DERIVED_DATA"
)
if [[ "$TARGET_TYPE" == "physical" ]]; then
  XCODEBUILD_ARGS+=(-allowProvisioningUpdates)
  if [[ -n "$DEVELOPMENT_TEAM" ]]; then
    XCODEBUILD_ARGS+=(DEVELOPMENT_TEAM="$DEVELOPMENT_TEAM" CODE_SIGN_STYLE=Automatic)
  fi
fi

xcodebuild build "${XCODEBUILD_ARGS[@]}"

# 6. Resolve .app path and bundle ID from build settings
BUILD_SETTINGS="$(xcodebuild -showBuildSettings \
  -workspace "$WORKSPACE" \
  -scheme "$SCHEME" \
  -configuration Debug \
  -destination "$DESTINATION" \
  -derivedDataPath "$DERIVED_DATA")"

TARGET_BUILD_DIR="$(printf '%s\n' "$BUILD_SETTINGS" | awk -F ' = ' '/^[[:space:]]*TARGET_BUILD_DIR =/ {print $2; exit}')"
FULL_PRODUCT_NAME="$(printf '%s\n' "$BUILD_SETTINGS" | awk -F ' = ' '/^[[:space:]]*FULL_PRODUCT_NAME =/ {print $2; exit}')"
APP_PATH="$TARGET_BUILD_DIR/$FULL_PRODUCT_NAME"

if [[ ! -d "$APP_PATH" ]]; then
  echo "Error: Built app not found at '$APP_PATH'. Is '$SCHEME' an app scheme?" >&2
  exit 1
fi

BUNDLE_ID="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$APP_PATH/Info.plist" 2>/dev/null || \
  printf '%s\n' "$BUILD_SETTINGS" | awk -F ' = ' '/^[[:space:]]*PRODUCT_BUNDLE_IDENTIFIER =/ {print $2; exit}')"

# 7. Install and launch
if [[ "$TARGET_TYPE" == "physical" ]]; then
  echo "==> Installing $FULL_PRODUCT_NAME ($BUNDLE_ID) on device..."
  xcrun devicectl device install app --device "$DEVICE_ID" "$APP_PATH"

  LAUNCH_ARGS=(device process launch --device "$DEVICE_ID" --terminate-existing)
  if [[ "$ATTACH_CONSOLE" == true ]]; then
    LAUNCH_ARGS+=(--console)
  fi
  LAUNCH_ARGS+=("$BUNDLE_ID")

  echo "==> Launching $BUNDLE_ID..."
  xcrun devicectl "${LAUNCH_ARGS[@]}"
else
  echo "==> Booting simulator ($DEVICE_ID)..."
  xcrun simctl boot "$DEVICE_ID" 2>/dev/null || true
  open -a Simulator --args -CurrentDeviceUDID "$DEVICE_ID"
  xcrun simctl bootstatus "$DEVICE_ID" -b

  echo "==> Installing $FULL_PRODUCT_NAME ($BUNDLE_ID) on simulator..."
  xcrun simctl install "$DEVICE_ID" "$APP_PATH"

  echo "==> Launching $BUNDLE_ID..."
  xcrun simctl terminate "$DEVICE_ID" "$BUNDLE_ID" 2>/dev/null || true
  if [[ "$ATTACH_CONSOLE" == true ]]; then
    xcrun simctl launch --console-pty "$DEVICE_ID" "$BUNDLE_ID"
  else
    xcrun simctl launch "$DEVICE_ID" "$BUNDLE_ID"
  fi
fi
