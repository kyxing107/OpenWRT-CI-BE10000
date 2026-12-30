#!/bin/bash
# SPDX-License-Identifier: MIT
# 为 honk（CO-RE eBPF）开启内核 BTF 与必需的数据面内核选项
# 仅 IPQ95XX-HONK-ADG 在 make defconfig 前调用

set -euo pipefail

WRT_TARGET=${WRT_TARGET:?WRT_TARGET is required}
WRT_SUBTARGET=${WRT_SUBTARGET:?WRT_SUBTARGET is required}

if ! command -v pahole >/dev/null 2>&1; then
	echo "pahole is required to build CONFIG_DEBUG_INFO_BTF (install dwarves)" >&2
	exit 1
fi

KVER=$(sed -n 's/^KERNEL_PATCHVER:=//p' "./target/linux/$WRT_TARGET/Makefile" | head -n1)
[ -n "$KVER" ] || { echo "cannot determine KERNEL_PATCHVER for $WRT_TARGET" >&2; exit 1; }

KCFG="./target/linux/$WRT_TARGET/$WRT_SUBTARGET/config-$KVER"
if [ ! -f "$KCFG" ]; then
	KCFG=$(find "./target/linux/$WRT_TARGET/$WRT_SUBTARGET" -maxdepth 1 -type f -name 'config-*' | head -n1)
fi
[ -n "$KCFG" ] && [ -f "$KCFG" ] || { echo "kernel config not found for $WRT_TARGET/$WRT_SUBTARGET" >&2; exit 1; }

# 布尔型必需项；tristate 项（kmod-sched-bpf / kmod-veth / kmod-nft-queue 等）
# 由 honk 的 DEPENDS 自动以模块形式启用，避免与内建选项冲突。
OPTIONS=(
	DEBUG_INFO
	DEBUG_INFO_BTF
	BPF
	BPF_SYSCALL
	BPF_JIT
	CGROUP_BPF
	NET_SCHED
	NET_NS
	FUNCTION_TRACER
	DYNAMIC_FTRACE
)
for OPT in "${OPTIONS[@]}"; do
	sed -i "/^CONFIG_${OPT}\(=.*\| is not set\)/d" "$KCFG"
done
{
	echo "# honk / CO-RE eBPF kernel requirements"
	for OPT in "${OPTIONS[@]}"; do
		echo "CONFIG_${OPT}=y"
	done
} >> "$KCFG"

echo "Applied honk kernel options (BTF enabled) to $KCFG"
