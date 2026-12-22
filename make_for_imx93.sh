#!/bin/bash
BASEDIR="$(cd "$(dirname "$0")" && pwd)"
TARGET=imx93
[ "$SDK_LOC" ] || SDK_LOC=/shared/fsl-imx-wayland/6.6-nanbield
[ "$SDK_NAME" ] || SDK_NAME=armv8a-poky-linux

[ ! -e ${SDK_LOC}/environment-setup-${SDK_NAME} ] && {
    echo "Sorry, please verify: ${SDK_LOC}/environment-setup-${SDK_NAME}"
    exit 1
}

. ${SDK_LOC}/environment-setup-${SDK_NAME}

SYSROOT=${SDK_LOC}/sysroots/${SDK_NAME}
export PKG_CONFIG="pkg-config"
export PKG_CONFIG_SYSROOT_DIR="${SYSROOT}"
export PKG_CONFIG_PATH="${SYSROOT}/usr/lib/pkgconfig:${SYSROOT}/usr/share/pkgconfig"

cd wpa_supplicant || exit 1

if [ "$1" = "clean" ]; then
    make clean
    rc=$?
    rm -f .build_target
    exit $rc
fi

# Auto-clean on target switch
if [ -f .build_target ] && [ "$(cat .build_target)" != "$TARGET" ]; then
    echo "Target changed from $(cat .build_target) to ${TARGET}, cleaning..."
    make clean
fi

[ ! -f .config ] && cp defconfig .config

make \
    CC="$CC" \
    EXTRA_CFLAGS="$CFLAGS" \
    LDFLAGS="$LDFLAGS" \
    -j$(nproc) \
    "$@"
rc=$?

if [ $rc -eq 0 ]; then
    echo "$TARGET" > .build_target
    echo ""
    echo "Build successful (${TARGET}):"
    file wpa_supplicant wpa_cli wpa_passphrase 2>/dev/null

    # Copy to wlan-package
    PKG_BIN="${BASEDIR}/../wlan-package/dist/wlan/opt/wlan/bin"
    if [ -d "$PKG_BIN" ]; then
        cp wpa_supplicant "${PKG_BIN}/wpa_supplicant.${TARGET}" || exit 1
        cp wpa_cli "${PKG_BIN}/wpa_cli.${TARGET}" || exit 1
        echo "Copied to wlan-package: wpa_supplicant.${TARGET}, wpa_cli.${TARGET}"
    fi
fi

exit $rc
