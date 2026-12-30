#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKSPACE="$ROOT_DIR/Learnly.xcworkspace"

SCHEME=""
TARGET_TYPE=""
DEVICE_ID="${DEVICE_ID:-}"
DEVELOPMENT_TEAM="${DEVELOPMENT_TEAM:-}"
DO_INSTALL=false
DO_GENERATE=false
DO_CLEAN=false
ONLY_TESTING=()
SKIP_TESTING=()
RESULT_BUNDLE_PATH=""

usage() {
  cat <<'EOF'
Usage: ./scripts/test.sh [options]

Build and run Learnly unit tests on an iOS Simulator or physical iOS device
using Tuist + xcodebuild (no Xcode.app needed).

Options:
  -s, --scheme <name>         Xcode scheme to test (prompts to choose if omitted)
                              Examples: Learnly-Workspace, Learnly, Auth, Catalog,
                              Profile, Authentication, GraphQL, Networking
      --simulator             Run on an iOS Simulator (skips target type prompt)
      --physical              Run on a physical iOS device (skips target type prompt;
                              only supported by schemes with a host app, e.g. Learnly)
  -d, --device <udid>         Device/Simulator UDID (prompts to choose if omitted)
  -t, --team <id>             Apple Development Team ID for physical devices (prompts if omitted)
      --only <identifier>     Run only the specified test target/class/method (repeatable)
                              Example: --only CatalogTests/CatalogSearchTests
      --skip <identifier>     Skip the specified test target/class/method (repeatable)
      --result-bundle <path>  Write an .xcresult bundle to the given path
  -g, --generate              Run `tuist generate --no-open` before testing
  -i, --install               Run `tuist install` and `tuist generate --no-open` before testing
      --clean                 Remove derived data (.build/simulator or .build/device) before testing
  -h, --help                  Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -s|--scheme)
      SCHEME="${2:?Missing value for $1}"
      shift 2
      ;;
    --simulator)
      TARGET_TYPE="simulator"
      shift
      ;;
    --physical)
      TARGET_TYPE="physical"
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
    --only)
      ONLY_TESTING+=("${2:?Missing value for $1}")
      shift 2
      ;;
    --skip)
      SKIP_TESTING+=("${2:?Missing value for $1}")
      shift 2
      ;;
    --result-bundle)
      RESULT_BUNDLE_PATH="${2:?Missing value for $1}"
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

# 2. Discover testable schemes and choose which tests to run
discover_test_schemes() {
  python3 - "$WORKSPACE" "$@" <<'PY'
import os, sys, xml.etree.ElementTree as ET

workspace_path = sys.argv[1]
root_dir = os.path.dirname(workspace_path)

only_targets = set()
skip_targets = set()
mode = None
for arg in sys.argv[2:]:
    if arg == "--only":
        mode = "only"
    elif arg == "--skip":
        mode = "skip"
    elif mode == "only":
        only_targets.add(arg.split("/", 1)[0])
        mode = None
    elif mode == "skip":
        if "/" not in arg:
            skip_targets.add(arg)
        mode = None

def resolve_loc(loc, current_dir):
    if loc.startswith("group:"):
        return os.path.normpath(os.path.join(current_dir, loc[len("group:"):]))
    if loc.startswith("container:"):
        return os.path.normpath(os.path.join(root_dir, loc[len("container:"):]))
    if loc.startswith("absolute:"):
        return loc[len("absolute:"):]
    return current_dir

projects = []
ws_data = os.path.join(workspace_path, "contents.xcworkspacedata")
def walk(elem, current_dir):
    for child in elem:
        loc = child.attrib.get("location", "")
        if child.tag == "Group":
            next_dir = resolve_loc(loc, current_dir) if loc else current_dir
            walk(child, next_dir)
        elif child.tag == "FileRef":
            full = resolve_loc(loc, current_dir)
            if full.endswith(".xcodeproj") and os.path.isdir(full):
                projects.append(full)

if os.path.exists(ws_data):
    walk(ET.parse(ws_data).getroot(), root_dir)

scheme_files = []
ws_schemes_dir = os.path.join(workspace_path, "xcshareddata", "xcschemes")
if os.path.isdir(ws_schemes_dir):
    for f in os.listdir(ws_schemes_dir):
        if f.endswith(".xcscheme"):
            scheme_files.append((os.path.join(ws_schemes_dir, f), root_dir))

for proj in projects:
    proj_schemes_dir = os.path.join(proj, "xcshareddata", "xcschemes")
    if os.path.isdir(proj_schemes_dir):
        for f in os.listdir(proj_schemes_dir):
            if f.endswith(".xcscheme"):
                scheme_files.append((os.path.join(proj_schemes_dir, f), os.path.dirname(proj)))

pbxproj_has_host = {}
def project_has_test_host(proj_path):
    if proj_path not in pbxproj_has_host:
        pbx = os.path.join(proj_path, "project.pbxproj")
        try:
            with open(pbx, "r", encoding="utf-8", errors="ignore") as f:
                pbxproj_has_host[proj_path] = "TEST_HOST =" in f.read()
        except OSError:
            pbxproj_has_host[proj_path] = False
    return pbxproj_has_host[proj_path]

schemes = {}
for scheme_path, base_dir in scheme_files:
    name = os.path.splitext(os.path.basename(scheme_path))[0]
    try:
        tree = ET.parse(scheme_path)
    except ET.ParseError:
        continue
    testables = []
    for tref in tree.findall(".//TestAction/Testables/TestableReference"):
        if tref.attrib.get("skipped") == "YES":
            continue
        bref = tref.find("BuildableReference")
        if bref is None:
            continue
        target_name = bref.attrib.get("BlueprintName", "")
        container = bref.attrib.get("ReferencedContainer", "")
        proj_path = ""
        if container.startswith("container:"):
            proj_path = os.path.normpath(os.path.join(base_dir, container[len("container:"):]))
        has_host = project_has_test_host(proj_path) if proj_path else False
        testables.append((target_name, has_host))
    if testables:
        schemes[name] = testables

def sort_key(item):
    name = item[0]
    if name == "Learnly-Workspace":
        return (0, name)
    if name == "Learnly":
        return (1, name)
    return (2, name)

for name, testables in sorted(schemes.items(), key=sort_key):
    active = testables
    if only_targets:
        filtered = [t for t in active if t[0] in only_targets]
        if filtered:
            active = filtered
    if skip_targets:
        active = [t for t in active if t[0] not in skip_targets]
    can_physical = bool(active) and all(h for _, h in active)
    targets_str = "all tests" if name == "Learnly-Workspace" else ", ".join(t for t, _ in testables)
    compat = "simulator & physical device" if can_physical else "simulator only"
    print(f"{name}\t{'yes' if can_physical else 'no'}\t{name} ({targets_str} — {compat})")
PY
}

FILTER_ARGS=()
if [[ ${#ONLY_TESTING[@]} -gt 0 ]]; then
  for target in "${ONLY_TESTING[@]}"; do
    FILTER_ARGS+=(--only "$target")
  done
fi
if [[ ${#SKIP_TESTING[@]} -gt 0 ]]; then
  for target in "${SKIP_TESTING[@]}"; do
    FILTER_ARGS+=(--skip "$target")
  done
fi

SCHEME_LINES=()
while IFS= read -r line; do
  [[ -n "$line" ]] && SCHEME_LINES+=("$line")
done < <(
  if [[ ${#FILTER_ARGS[@]} -gt 0 ]]; then
    discover_test_schemes "${FILTER_ARGS[@]}"
  else
    discover_test_schemes
  fi
)

SUPPORTS_PHYSICAL="unknown"

if [[ -z "$SCHEME" ]]; then
  PROMPT_SCHEMES=()
  if [[ "$TARGET_TYPE" == "physical" ]]; then
    for entry in "${SCHEME_LINES[@]}"; do
      rest="${entry#*$'\t'}"
      compat="${rest%%$'\t'*}"
      if [[ "$compat" == "yes" ]]; then
        PROMPT_SCHEMES+=("$entry")
      fi
    done
    if [[ ${#PROMPT_SCHEMES[@]} -eq 0 ]]; then
      echo "Error: No test schemes in this workspace support running on a physical iOS device." >&2
      exit 1
    fi
  else
    PROMPT_SCHEMES=("${SCHEME_LINES[@]}")
  fi

  if [[ ${#PROMPT_SCHEMES[@]} -eq 0 ]]; then
    echo "Error: No testable schemes found in $WORKSPACE." >&2
    exit 1
  fi

  echo "==> Choose tests to run:"
  for i in "${!PROMPT_SCHEMES[@]}"; do
    entry="${PROMPT_SCHEMES[$i]}"
    label="${entry#*$'\t'}"
    label="${label#*$'\t'}"
    echo "  $((i + 1))) $label"
  done

  while true; do
    read -r -p "Select tests [1]: " choice
    choice="${choice:-1}"
    if [[ "$choice" =~ ^[0-9]+$ ]] && (( choice >= 1 && choice <= ${#PROMPT_SCHEMES[@]} )); then
      selected="${PROMPT_SCHEMES[$((choice - 1))]}"
      SCHEME="${selected%%$'\t'*}"
      rest="${selected#*$'\t'}"
      SUPPORTS_PHYSICAL="${rest%%$'\t'*}"
      echo "    Selected: ${rest#*$'\t'}"
      break
    fi
    echo "Please enter a number between 1 and ${#PROMPT_SCHEMES[@]}."
  done
else
  for entry in "${SCHEME_LINES[@]}"; do
    entry_scheme="${entry%%$'\t'*}"
    if [[ "$entry_scheme" == "$SCHEME" ]]; then
      rest="${entry#*$'\t'}"
      SUPPORTS_PHYSICAL="${rest%%$'\t'*}"
      break
    fi
  done
fi

# 3. Choose target type (simulator vs physical device)
if [[ "$SUPPORTS_PHYSICAL" == "no" ]]; then
  if [[ "$TARGET_TYPE" == "physical" ]]; then
    echo "Error: Scheme '$SCHEME' contains logic tests without a host app and cannot run on a physical iOS device." >&2
    echo "Tip: run with --simulator, or choose a host-app test scheme (e.g. -s Learnly)." >&2
    exit 1
  fi
  if [[ -n "$DEVICE_ID" ]] && ! xcrun simctl list devices available -j | grep -q "\"$DEVICE_ID\""; then
    echo "Error: Device '$DEVICE_ID' is not an available iOS Simulator, and scheme '$SCHEME' cannot run on a physical iOS device." >&2
    exit 1
  fi
  if [[ -z "$TARGET_TYPE" ]]; then
    echo "==> Scheme '$SCHEME' requires iOS Simulator (logic tests without a host app)."
  fi
  TARGET_TYPE="simulator"
elif [[ -z "$TARGET_TYPE" ]]; then
  if [[ -n "$DEVICE_ID" ]]; then
    if xcrun simctl list devices available -j | grep -q "\"$DEVICE_ID\""; then
      TARGET_TYPE="simulator"
    else
      TARGET_TYPE="physical"
    fi
  else
    echo "==> Choose target:"
    echo "  1) Simulator"
    echo "  2) Physical device"
    while true; do
      read -r -p "Select target [1]: " choice
      choice="${choice:-1}"
      case "$choice" in
        1) TARGET_TYPE="simulator"; break ;;
        2) TARGET_TYPE="physical"; break ;;
        *) echo "Please enter 1 or 2." ;;
      esac
    done
  fi
fi

# 4. Select device or simulator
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

# 5. Select Apple Development team (physical device only)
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

# 6. Run tests
DESTINATION="platform=$DESTINATION_PLATFORM,id=$DEVICE_ID"
echo "==> Testing scheme '$SCHEME' on $DESTINATION_PLATFORM ($DEVICE_ID)..."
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
if [[ ${#ONLY_TESTING[@]} -gt 0 ]]; then
  for target in "${ONLY_TESTING[@]}"; do
    XCODEBUILD_ARGS+=("-only-testing:$target")
  done
fi
if [[ ${#SKIP_TESTING[@]} -gt 0 ]]; then
  for target in "${SKIP_TESTING[@]}"; do
    XCODEBUILD_ARGS+=("-skip-testing:$target")
  done
fi
if [[ -n "$RESULT_BUNDLE_PATH" ]]; then
  XCODEBUILD_ARGS+=(-resultBundlePath "$RESULT_BUNDLE_PATH")
fi

xcodebuild test "${XCODEBUILD_ARGS[@]}"
