#!/bin/bash
# diy-part1.sh
set -e

# 1. 添加 FUjr/QModem 官方稳定维护分支
echo 'src-git qmodem https://github.com/FUjr/QModem.git;stable' >> feeds.conf.default

# 2. 修改默认 LAN IP 为 192.168.10.1
sed -i 's/192.168.1.1/192.168.10.1/g' package/base-files/files/bin/config_generate

# 3. 修改默认 root 密码为 password (使用 ImmortalWrt 标准的 SHA-256 哈希写入)
ROOT_HASH=$(openssl passwd -5 'password')
if [ -z "$ROOT_HASH" ]; then
  echo "Error: failed to generate password hash"
  exit 1
fi
sed -i "s|^root:[^:]*:|root:${ROOT_HASH}:|" package/base-files/files/etc/shadow
