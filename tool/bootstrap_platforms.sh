#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if [[ ! -d android || ! -d ios ]]; then
  flutter create --project-name near --org com.artclassstudio --platforms=android,ios --no-pub .
fi

python3 - <<'PY'
from pathlib import Path
import plistlib
import xml.etree.ElementTree as ET

android_manifest = Path("android/app/src/main/AndroidManifest.xml")
ios_info = Path("ios/Runner/Info.plist")

if not android_manifest.is_file() or not ios_info.is_file():
    raise SystemExit("Flutter did not generate the Android and iOS runner files.")

android_ns = "http://schemas.android.com/apk/res/android"
ET.register_namespace("android", android_ns)
tree = ET.parse(android_manifest)
root = tree.getroot()

for permission in (
    "android.permission.ACCESS_COARSE_LOCATION",
    "android.permission.ACCESS_FINE_LOCATION",
):
    exists = any(
        item.attrib.get(f"{{{android_ns}}}name") == permission
        for item in root.findall("uses-permission")
    )
    if not exists:
        ET.SubElement(
            root,
            "uses-permission",
            {f"{{{android_ns}}}name": permission},
        )

tree.write(android_manifest, encoding="utf-8", xml_declaration=True)

info = plistlib.loads(ios_info.read_bytes())
info["NSLocationWhenInUseUsageDescription"] = (
    "NEAR uses your location only when you choose to find products and services near you."
)
ios_info.write_bytes(
    plistlib.dumps(info, fmt=plistlib.FMT_XML, sort_keys=False)
)
PY

echo "Android and iOS runners are ready with foreground-only location permission."
