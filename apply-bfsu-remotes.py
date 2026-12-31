#!/usr/bin/env python3
# Patch .repo/manifests/default.xml to use BFSU mirrors for LineageOS and AOSP remotes.
# Run from repo root: python3 apply-bfsu-remotes.py
import os, sys, xml.etree.ElementTree as ET

root_dir = os.getcwd()
p = os.path.join(root_dir, ".repo/manifests/default.xml")
if not os.path.exists(p):
    sys.exit(f"not a repo checkout (missing {p})")

tree = ET.parse(p)
root = tree.getroot()
changed = []
for rem in root.findall("remote"):
    name = rem.get("name")
    if name == "aosp":
        old = rem.get("fetch")
        rem.set("fetch", "https://mirrors.bfsu.edu.cn/git/AOSP/")
        changed.append((name, old, rem.get("fetch")))
    elif name == "github":
        old = rem.get("fetch")
        rem.set("fetch", "https://mirrors.bfsu.edu.cn/git/lineageOS/")
        changed.append((name, old, rem.get("fetch")))

ET.indent(tree, space="  ")
tree.write(p, encoding="utf-8", xml_declaration=True)
for n, o, v in changed:
    print(f"remote {n}: {o} -> {v}")
print("BFSU remotes applied.")
