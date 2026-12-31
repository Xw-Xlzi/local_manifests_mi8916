#!/usr/bin/env bash
# Run this AFTER `repo init -u https://mirrors.bfsu.edu.cn/git/lineageOS/LineageOS/android.git -b lineage-20.0 --git-lfs`
set -e
python3 - <<'PYEOF'
import xml.etree.ElementTree as ET
p = ".repo/manifests/default.xml"
tree = ET.parse(p)
root = tree.getroot()

# Remove existing github remote and re-add lineage + aosp
for r in list(root.findall("remote")):
    if r.get("name") == "github":
        root.remove(r)

for r in list(root.findall("remote")):
    if r.get("name") in ("lineage", "aosp"):
        root.remove(r)

r1 = ET.Element("remote", {"name": "lineage", "fetch": "https://mirrors.bfsu.edu.cn/git/lineageOS/", "review": "review.lineageos.org"})
r2 = ET.Element("remote", {"name": "aosp", "fetch": "https://mirrors.bfsu.edu.cn/git/AOSP/", "review": "android-review.googlesource.com"})
root.insert(0, r2)
root.insert(0, r1)

default = root.find("default")
if default is not None:
    default.set("remote", "lineage")

for proj in root.findall("project"):
    name = proj.get("name", "")
    if name.startswith("LineageOS/"):
        proj.set("remote", "lineage")
        # keep revision from default unless specified
    else:
        proj.set("remote", "aosp")
        # For non-LineageOS (AOSP upstream) projects: keep their branch/revision only if they exist on AOSP mirror;
        # AOSP mirror tags android-13.0.0_r* exist; branch lineage-20.0 does NOT exist on AOSP mirror!
        if "revision" not in proj:
            proj.set("revision", "refs/tags/android-13.0.0_r1")

# format
ET.indent(tree, space="  ")
tree.write(p, encoding="utf-8", xml_declaration=True)
print("default.xml updated for BFSU mirrors.")
PYEOF
