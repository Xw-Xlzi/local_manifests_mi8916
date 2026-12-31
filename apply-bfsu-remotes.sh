#!/usr/bin/env bash
# Run this AFTER: repo init -u https://mirrors.bfsu.edu.cn/git/lineageOS/LineageOS/android.git -b lineage-20.0
set -e
cd .repo/manifests
# Point github remote (all LineageOS/* repos) to BFSU lineageOS mirror
sed -i 's|name="github"|name="github" fetch="https://mirrors.bfsu.edu.cn/git/lineageOS/"|g' default.xml
sed -i 's|fetch="\.\."|fetch="https://mirrors.bfsu.edu.cn/git/lineageOS/"|g' default.xml
# Point aosp remote (all platform/* repos) to BFSU AOSP mirror
sed -i 's|fetch="https://android.googlesource.com"|fetch="https://mirrors.bfsu.edu.cn/git/AOSP/"|g' default.xml
sed -i 's|fetch="https://android.googlesource.com"|fetch="https://mirrors.bfsu.edu.cn/git/AOSP/"|g' snippets/*.xml 2>/dev/null || true

# In local manifest, any LineageOS project specified via remote="github" also uses BFSU mirror
cd ../..
sed -i 's|name="github"|name="github"|g' .repo/local_manifests/mi8916-los20-bfsu.xml 2>/dev/null || true

echo "BFSU remotes applied."
grep -E '<remote|<default' .repo/manifests/default.xml
