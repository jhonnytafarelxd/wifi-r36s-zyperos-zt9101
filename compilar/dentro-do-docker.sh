#!/bin/bash
# Roda dentro do container, chamado por compilar.sh.
set -euo pipefail
ZYPEROS=v1.1.2
KERNEL=7.1.2
KERNEL_SHA=37198c93727be247c9fb5309bb86cd5e496c61e5322cd8c4eca9476bb0b5883f
TAR=/w/linux-$KERNEL.tar.xz
K=/w/linux; O=/w/out; Z=/w/zyperos/plastron/buildroot

[ -f "$TAR" ] || curl -fL --retry 2 -o "$TAR" "https://cdn.kernel.org/pub/linux/kernel/v7.x/linux-$KERNEL.tar.xz"
echo "$KERNEL_SHA  $TAR" | sha256sum -c
if [ ! -d "$Z" ]; then
	rm -rf /w/zyperos
	git -c advice.detachedHead=false clone --quiet --depth 1 --branch "$ZYPEROS" --filter=blob:none --sparse https://github.com/tarikbc/ZyperOS.git /w/zyperos
	git -C /w/zyperos sparse-checkout set plastron
fi

# O kernel do console: kernel.org com os patches e a configuracao do ZyperOS
rm -rf "$K" "$O"; mkdir -p "$K" "$O" /src
tar -C "$K" --strip-components=1 -xJf "$TAR"
cd "$K"
for p in "$Z"/board/px2/patches/linux/*.patch; do patch -p1 -s --batch < "$p"; done
cp "$Z/board/px2/dts/rk3326.dtsi" "$Z"/board/r36s/dts/* arch/arm64/boot/dts/rockchip/
ln -sfn "$Z" /src/buildroot
k() { make -s -C "$K" O="$O" ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- -j"$(nproc)" "$@"; }
cp "$Z/board/px2/linux.config" "$O/.config"
ARCH=arm64 scripts/kconfig/merge_config.sh -m -O "$O" "$O/.config" "$Z/board/r36s/linux-r36s.fragment" > /dev/null
k olddefconfig
k modules_prepare
# Os simbolos que o kernel oficial exporta (lidos dele por simbolos.py): se o
# driver pedir um que o console nao tem, a compilacao para aqui.
cp /repo/compilar/Module.symvers "$O/Module.symvers"

rm -rf /w/drv; cp -r /repo/fonte/driver /w/drv; cd /w/drv
make -s ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- KSRC="$O" WDRV_DIR=/w/drv -j"$(nproc)" modules
mkdir -p /repo/saida
aarch64-linux-gnu-strip --strip-debug -o /repo/saida/zt9101_ztopmac_usb.ko zt9101_ztopmac_usb.ko
modinfo -F vermagic /repo/saida/zt9101_ztopmac_usb.ko
sha256sum /repo/saida/zt9101_ztopmac_usb.ko
