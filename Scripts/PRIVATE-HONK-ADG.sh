#!/bin/bash
# SPDX-License-Identifier: MIT
# 自定义插件源码补充 —— 仅 IPQ95XX-HONK-ADG 由 Scripts/Packages.sh 末尾 source
# 此时 UPDATE_PACKAGE 已定义。该变体只引入 honk + AdGuard Home 两套插件。

# GeoIP / GeoSite 规则数据（honk 运行时依赖，来自 kenzok8/small 的 v2ray-geodata）
UPDATE_PACKAGE "v2ray-geodata" "kenzok8/small" "master" "pkg"

# honk：eBPF 透明代理核心 + LuCI 管理界面 + Doona Web 面板
# 仓库为多包结构（honk/ 与 luci-app-honk/），用 pkg 模式分别复制到 ./package
UPDATE_PACKAGE "honk" "kenzok8/openwrt-honk" "main" "pkg" "luci-app-honk"

# AdGuard Home：仅替换 LuCI 界面为 kenzok78 适配版，保留 feeds 官方
# net/adguardhome 二进制，使 CONFIG_PACKAGE_luci-app-adguardhome_INCLUDE_binary 生效
rm -rf ./feeds/luci/applications/luci-app-adguardhome ./package/luci-app-adguardhome
git clone --depth=1 --single-branch --branch main \
	"https://github.com/kenzok78/luci-app-adguardhome.git" ./package/luci-app-adguardhome
