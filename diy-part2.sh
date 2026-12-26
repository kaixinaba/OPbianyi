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

# 1. 创建 OpenClash 内核目录
mkdir -p files/etc/openclash/core

# 2. 纯变量拼接完整接口地址（彻底避免网址显示被截断）
PROTO="https://"
HOST_API="api.github"
TLD=".com"
REPO_API="/repos/MetaCubeX/mihomo/releases/latest"

# 3. 获取最新正式版的 x86_64 通用兼容版内核真实下载链接
META_URL=$(curl -sL "${PROTO}${HOST_API}${TLD}${REPO_API}" | grep -oE '"browser_download_url": *"[^"]*mihomo-linux-amd64-compatible-v[0-9.]+\.gz"' | head -n 1 | cut -d '"' -f 4)

echo "解析到的内核下载地址: $META_URL"

# 4. 下载并解压为 clash_meta
if [ -n "$META_URL" ]; then
    curl -sL "$META_URL" | gunzip -c > files/etc/openclash/core/clash_meta
    chmod 0755 files/etc/openclash/core/clash_meta
fi

# 5. 严格校验文件大小（确保大于 10MB，否则直接报错终止，不打包空文件）
FILE_SIZE=$(stat -c%s "files/etc/openclash/core/clash_meta" 2>/dev/null || echo 0)
if [ "$FILE_SIZE" -lt 10485760 ]; then
    echo "错误：Meta 内核下载失败或文件大小异常（当前字节数：$FILE_SIZE）！"
    exit 1
else
    echo "成功：Meta 内核已完整打包，实际大小: $(du -h files/etc/openclash/core/clash_meta | cut -f1)"
fi



