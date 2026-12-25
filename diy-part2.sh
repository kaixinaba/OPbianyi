#!/bin/bash
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#
# Copyright (c) 2019-2024 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#

# Modify default IP
#sed -i 's/192.168.1.1/192.168.50.5/g' package/base-files/files/bin/config_generate

# Modify default theme
#sed -i 's/luci-theme-bootstrap/luci-theme-argon/g' feeds/luci/collections/luci/Makefile

# Modify hostname
#sed -i 's/OpenWrt/P3TERX-Router/g' package/base-files/files/bin/config_generate
# 修改默认管理 IP 为 192.168.2.1
sed -i 's/192.168.1.1/192.168.2.1/g' package/base-files/files/bin/config_generate
[ -f package/base-files/luci2/bin/config_generate ] && sed -i 's/192.168.1.1/192.168.2.1/g' package/base-files/luci2/bin/config_generate
mkdir -p package/base-files/files/etc/uci-defaults
cat << 'EOF' > package/base-files/files/etc/uci-defaults/99-clean-feeds
sed -i '/passwall/d;/openclash/d' /etc/apk/repositories.d/*.list 2>/dev/null
exit 0
EOF
chmod +x package/base-files/files/etc/uci-defaults/99-clean-feeds

# 创建 OpenClash 内核存放目录
mkdir -p files/etc/openclash/core

# 下载最新版 Meta (Mihomo) x86_64 通用兼容版内核并解压为 clash_meta
GH_HOST="https://github.com"
REPO_PATH="MetaCubeX/mihomo/releases/latest/download"
CORE_FILE="mihomo-linux-amd64-compatible.gz"

wget -qO- "${GH_HOST}/${REPO_PATH}/${CORE_FILE}" | gunzip -c > files/etc/openclash/core/clash_meta

# 赋予可执行权限
chmod 0755 files/etc/openclash/core/clash_meta

