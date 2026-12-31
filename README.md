# mi8916 (Redmi 2 / wt88047) LineageOS 20 + Linux 5.15 mainline

## Usage on a fresh LineageOS 20.0 source tree

```bash
# 1. Download LOS20 source
repo init -u https://github.com/LineageOS/android.git -b lineage-20.0
mkdir -p .repo/local_manifests
curl -o .repo/local_manifests/mi8916-los20.xml \
  https://raw.githubusercontent.com/Xw-Xlzi/local_manifests_mi8916/main/mi8916-los20.xml
repo sync -c -j$(nproc)

# 2. Build (product lineage_mi8916)
source build/envsetup.sh
breakfast mi8916 userdebug   # or: lunch lineage_mi8916-userdebug
mka bacon
```

## Partition layout mapping (non-dynamic, by-name)

- `/system` -> `/dev/block/by-name/userdata` (physical userdata partition, ext4 ro, first_stage_mount)
- `/vendor` -> `/dev/block/by-name/vendor` (pre-partitioned vendor partition, ext4 ro, first_stage_mount)
- `/data`   -> `/dev/block/by-name/system` (physical system partition, ext4/f2fs, latemount)

Flash:
- `boot.img` -> `boot` (contains lk2nd + kernel Image.gz + dtb)
- `vendor.img` -> `vendor`
- `system.img` (or GSI `system.img` arm64) -> `userdata`
- Format `system` partition as ext4 for `/data` before first boot (in recovery, select the correct block device or flash via TWRP adb shell mkfs.ext4 on by-name/system).
