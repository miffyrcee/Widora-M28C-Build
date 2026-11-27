#!/bin/bash
# diy-part1.sh
set -e

# 1. 添加 FUjr/QModem 官方稳定维护分支
echo 'src-git qmodem https://github.com/FUjr/QModem.git;stable' >> feeds.conf.default

# 2. 添加 EasyTier 官方稳定版本 (获取最新稳定 tag，避免 main 分支的 pre-release)
EASYTIER_TAG=$(git ls-remote --tags --refs https://github.com/EasyTier/luci-app-easytier.git \
  | awk -F/ '{print $NF}' \
  | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' \
  | sort -V \
  | tail -n 1)
if [ -z "$EASYTIER_TAG" ]; then
  echo "Error: failed to fetch latest stable EasyTier tag"
  exit 1
fi
echo "Using EasyTier stable tag: $EASYTIER_TAG"
echo "src-git easytier https://github.com/EasyTier/luci-app-easytier.git;${EASYTIER_TAG}" >> feeds.conf.default

# 3. 添加 luci-app-fan 风扇控制插件源
echo 'src-git openwrt_apps https://github.com/jjm2473/openwrt-apps.git;main' >> feeds.conf.default

# 4. 修改默认 LAN IP 为 192.168.10.1
sed -i 's/192.168.1.1/192.168.10.1/g' package/base-files/files/bin/config_generate

# 5. 修改默认 root 密码为 password (使用 ImmortalWrt 标准的 SHA-256 哈希写入)
ROOT_HASH=$(openssl passwd -5 'password')
if [ -z "$ROOT_HASH" ]; then
  echo "Error: failed to generate password hash"
  exit 1
fi
sed -i "s|^root:[^:]*:|root:${ROOT_HASH}:|" package/base-files/files/etc/shadow
