#!/bin/sh
# SPDX-License-Identifier: GPL-2.0-only
# Keep only the compatible feed recipes for config/x86_64.config.
set -eu

cd "$(dirname "$0")/.."

if [ ! -d package/feeds ]; then
	printf '%s\n' 'Run ./scripts/feeds install -a first.' >&2
	exit 1
fi

for dir in package package/feeds package/feeds/smpackage package/feeds/video; do
	if [ -L "$dir" ]; then
		printf 'Refusing to prune through directory symlink: %s\n' "$dir" >&2
		exit 1
	fi
done

# Only unlink entries created by scripts/feeds, not the recipes they point to.
drop_link() {
	link="package/feeds/$1/${2##*/}"
	if [ -L "$link" ] && [ "$(readlink "$link")" = "../../../feeds/$1/$2" ]; then
		printf 'Removing feed link %s\n' "$link"
		unlink "$link"
	elif [ -e "$link" ] || [ -L "$link" ]; then
		printf 'Not a link to the expected feed recipe: %s\n' "$link" >&2
		exit 1
	fi
}

# Keep the official natmap, ua2f, minieap and open-app-filter providers.
drop_link smpackage openwrt-natmap
drop_link smpackage UA2F/openwrt
drop_link smpackage openwrt-minieap
drop_link smpackage oaf
drop_link smpackage open-app-filter

# Retain the requested iKoolProxy and the MentoHUST implementation without
# a second copy of the init script provided by luci-app-mentohust.
drop_link smpackage luci-app-godproxy
drop_link smpackage MentoHUST-OpenWrt-ipk

# These unselected apps introduce cycles involving tor, PHP8, XZ or strongSwan.
for app in luci-app-torbp luci-app-nekobox luci-app-hermes luci-app-ipsec-server; do
	drop_link smpackage "$app"
done

# Qt5's OpenGL choice also creates a cycle. qBittorrent uses Qt6 from packages.
for src in qt5base qt5graphicaleffects qt5quick qt5quick-controls qt5script \
		qt5svg qt5tools qt5translations qt5virtualkeyboard; do
	drop_link video "frameworks/qt5/$src"
done
