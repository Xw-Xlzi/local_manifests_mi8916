# mi8916 (Redmi 2 / wt88047) LineageOS 20 + Linux 5.15 mainline

国内网络（无代理）请照下面 **BFSU 镜像** 流程操作。

## 1) 准备 Ubuntu 22.04 (WSL2) 用户与依赖

```bash
# 若刚导入，先建普通用户（WSL 默认 root 不可跑 repo）
useradd -m -s /bin/bash ubuntu && echo "ubuntu:123456" | chpasswd && usermod -aG sudo ubuntu
printf "[user]\ndefault=ubuntu\n" > /etc/wsl.conf
# 退出 wsl 重进：wsl --terminate ubuntu2204 ; wsl -d ubuntu2204

# 可选：apt 换 BFSU 源
sudo sed -i 's|http://archive.ubuntu.com/ubuntu|https://mirrors.bfsu.edu.cn/ubuntu|g; s|http://security.ubuntu.com/ubuntu|https://mirrors.bfsu.edu.cn/ubuntu|g' /etc/apt/sources.list

sudo apt update && sudo apt install -y \
  bc bison build-essential ccache curl flex g++-multilib gcc-multilib \
  git git-lfs gnupg gperf imagemagick protobuf-compiler xsltproc \
  zip zlib1g-dev lib32z1-dev libxml2-utils libssl-dev lz4 liblz4-tool \
  python3 python3-pip openjdk-17-jdk-headless libncurses-dev schedtool python-is-python3
```

## 2) 安装 repo 工具（BFSU 镜像）

```bash
mkdir -p ~/bin
curl https://mirrors.bfsu.edu.cn/git/git-repo -o ~/bin/repo
chmod +x ~/bin/repo
echo 'export PATH=$HOME/bin:$PATH' >> ~/.bashrc && source ~/.bashrc
```

## 3) 初始化源码树（BFSU 镜像）

```bash
mkdir -p ~/android && cd ~/android
repo init -u https://mirrors.bfsu.edu.cn/git/lineageOS/LineageOS/android.git -b lineage-20.0 --git-lfs --depth=1 --no-clone-bundle
```

## 4) 打补丁：AOSP remote 改到 BFSU

```bash
python3 - <<'PY'
import xml.etree.ElementTree as ET
p = ".repo/manifests/default.xml"
t = ET.parse(p); r = t.getroot()
for rem in r.findall("remote"):
    if rem.get("name") == "aosp":
        rem.set("fetch", "https://mirrors.bfsu.edu.cn/git/AOSP/")
    elif rem.get("name") == "github":
        rem.set("fetch", "https://mirrors.bfsu.edu.cn/git/lineageOS/")
ET.indent(t, space="  ")
t.write(p, encoding="utf-8", xml_declaration=True)
PY
```

(或使用本仓库的 `apply-bfsu-remotes.py`：`python3 apply-bfsu-remotes.py`)

## 5) 放 local manifest

```bash
mkdir -p .repo/local_manifests
curl -o .repo/local_manifests/mi8916-los20-bfsu.xml \
  https://gh-proxy.com/https://raw.githubusercontent.com/Xw-Xlzi/local_manifests_mi8916/main/mi8916-los20-bfsu.xml
```

## 6) 同步

```bash
repo sync -c --no-clone-bundle -j$(nproc)
```

## 7) 构建

```bash
source build/envsetup.sh
lunch lineage_mi8916-userdebug
mka bacon
```

## 分区映射（非动态，by-name）

- `/system` ← 物理 `userdata` 分区（刷 system.img / arm64 GSI 到这里）
- `/vendor` ← 物理 `vendor` 分区（刷 vendor.img）
- `/data`   ← 物理 `system` 分区（首次须格式化 ext4/f2fs）

## 备注

- 本仓库另外维护国际版清单 `mi8916-los20.xml`（直连 GitHub）。
- 中转站 `gh-proxy.com` 如失效，可把 `mi8916-los20-bfsu.xml` 里 `github-xw-proxy` 的 fetch 改成 `https://ghproxy.net/https://github.com/Xw-Xlzi`。
