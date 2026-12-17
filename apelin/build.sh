#!/bin/sh
# PowerApp 中文版外部构建脚本（由 apelin_project_build 运行）
# 用设备上的 clang 直接编译 .m/.c 成 app 可执行文件，打包成 roothide/rootless .deb。
set -eu

: "${APELIN_PACKAGE_DIR:?run this through apelin_project_build}"
: "${APELIN_PROJECT_ROOT:?}" "${APELIN_BOOTSTRAP:?}" "${APELIN_ARCHITECTURE:?}"
: "${APELIN_BUILD_ID:?}" "${TMPDIR:?}"
: "${APELIN_PREFIX?}" # roothide 上为空

PACKAGE_ID="com.mingzi88066.powerappzh"
VERSION="7.1"
APP_NAME="PowerApp"

stage="$(mktemp -d "${TMPDIR:?}stage.XXXXXX")"
trap 'rm -rf -- "${stage:?}"' EXIT
objdir="$(mktemp -d "${TMPDIR:?}obj.XXXXXX")"
trap 'rm -rf -- "${objdir:?}"' EXIT

cd "$APELIN_PROJECT_ROOT/PowerApp"

# --- 编译（arm64e 对 roothide；rootless 为 arm64 + arm64e 合并）---
case "$APELIN_BOOTSTRAP" in
  roothide) ARCHES="arm64e" ;;
  rootless) ARCHES="arm64 arm64e" ;;
  *) echo "unknown bootstrap: $APELIN_BOOTSTRAP" >&2; exit 1 ;;
esac

SOURCES="main.m AppDelegate.m UIBuilder.m ViewController.m SettingsViewController.m ChangelogViewController.m DTCustomTextView.m UITextView+Bold+Italic+Color.m DTLockDevice.c"

OBJS=""
for src in $SOURCES; do
  for arch in $ARCHES; do
    clang -c -arch "$arch" \
      -fobjc-arc -fmodules -fcxx-modules \
      -miphoneos-version-min=14.0 \
      -F"$SDKROOT/System/Library/PrivateFrameworks" \
      -DPACKAGE_ID='"'"$PACKAGE_ID"'"' \
      -DAPELIN_BUILD_ID="\"$APELIN_BUILD_ID\"" \
      "$src" -o "$objdir/$src.$arch.o"
  done
done

# 每个 arch 链接一次，再 lipo 合并
mkdir -p "$objdir/link"
for arch in $ARCHES; do
  OBJS_ARCH=""
  for src in $SOURCES; do
    OBJS_ARCH="$OBJS_ARCH $objdir/$src.$arch.o"
  done
  # shellcheck disable=SC2086
  clang -arch "$arch" \
    -miphoneos-version-min=14.0 \
    -F"$SDKROOT/System/Library/PrivateFrameworks" \
    -framework UIKit -framework Foundation -framework CoreFoundation \
    -framework CoreGraphics -framework QuartzCore \
    -framework SpringBoardServices -framework GraphicsServices \
    -lobjc \
    $OBJS_ARCH -o "$objdir/link/$APP_NAME.$arch"
done

if [ "$(echo $ARCHES | wc -w)" -gt 1 ]; then
  lipo -create "$objdir/link/$APP_NAME.arm64" "$objdir/link/$APP_NAME.arm64e" -output "$objdir/link/$APP_NAME"
else
  mv "$objdir/link/$APP_NAME.$ARCHES" "$objdir/link/$APP_NAME"
fi

# --- ldid 伪签名 ---
ldid -S "$objdir/link/$APP_NAME"

# --- 布局 .app 包 ---
appdir="$stage/$APELIN_PREFIX/Applications/$APP_NAME.app"
mkdir -p "$appdir"
cp "$objdir/link/$APP_NAME" "$appdir/$APP_NAME"

# 图标
cp Icon-60.png "$appdir/Icon-60.png"
cp Icon-60@2x.png "$appdir/Icon-60@2x.png"
cp Icon-60@3x.png "$appdir/Icon-60@3x.png"
mkdir -p "$appdir/AltIcons"
for name in blueIcon originalIcon outsetIcon whiteIcon; do
  for size in 20 29 40 60 76 83.5; do
    cp "../AltIcons/${name}-${size}@2x.png" "$appdir/AltIcons/${name}-${size}@2x.png" 2>/dev/null || true
    cp "../AltIcons/${name}-${size}@3x.png" "$appdir/AltIcons/${name}-${size}@3x.png" 2>/dev/null || true
  done
done

# 其他资源：快捷操作图标、设置页图标、更新日志、设备列表
mkdir -p "$appdir/Assets"
for img in Reboot Shutdown Respring SafeMode; do
  cp "Assets.xcassets/${img}.imageset/${img}@2x.png" "$appdir/Assets/${img}@2x.png"
  cp "Assets.xcassets/${img}.imageset/${img}@3x.png" "$appdir/Assets/${img}@3x.png"
done
for img in paypal twitter repoIcon githubBlack githubWhite projBlueIcon projInIcon projOrigIcon projOutIcon projWhiteIcon; do
  srcfile="$(ls Assets.xcassets/${img}.imageset/ | grep -v Contents.json | head -1)"
  cp "Assets.xcassets/${img}.imageset/$srcfile" "$appdir/Assets/$srcfile"
done
cp cLog.txt "$appdir/cLog.txt"
cp devices.plist "$appdir/devices.plist"

# Info.plist（把 Xcode 变量替换成实际值）
sed -e "s/\$(EXECUTABLE_NAME)/$APP_NAME/" \
    -e "s/\$(PRODUCT_BUNDLE_IDENTIFIER)/$PACKAGE_ID/" \
    -e "s/\$(PRODUCT_NAME)/$APP_NAME/" \
    -e "s/\$(MARKETING_VERSION)/$VERSION/" \
    -e "s/\$(CURRENT_PROJECT_VERSION)/1/" \
    Info.plist > "$appdir/Info.plist"
# 快捷操作图标引用 Assets 下图片
plutil_lib()
{
  # 兼容 GNU 环境：用 python3 处理 plist，避免不同 plutil 实现差异
  python3 - "$appdir/Info.plist" <<'PYEOF'
import plistlib, sys
p = sys.argv[1]
with open(p, 'rb') as f:
    d = plistlib.load(f)
d['CFBundleIconFiles'] = ['Icon-60']
d['CFBundleIconName'] = 'AppIcon'
for item in d.get('UIApplicationShortcutItems', []):
    icon = item.get('UIApplicationShortcutItemIconFile')
    if icon:
        item['UIApplicationShortcutItemIconFile'] = 'Assets/' + icon
with open(p, 'wb') as f:
    plistlib.dump(d, f)
PYEOF
}
plutil_lib

# --- DEBIAN/control ---
mkdir -p "$stage/$APELIN_PREFIX/DEBIAN"
cat > "$stage/$APELIN_PREFIX/DEBIAN/control" <<EOF
Package: $PACKAGE_ID
Version: $VERSION
Architecture: $APELIN_ARCHITECTURE
Maintainer: mingzi88066 <mingzi88066@users.noreply.github.com>
Depends: firmware (>= 14.0)
Description: PowerApp 简体中文版：越狱设备重启/关机/软重启/注销/安全模式/刷新缓存工具（基于 Dave1482/PowerApp 7.0 汉化，去除首次启动提示与联网更新检查）
Name: PowerApp 中文版
Author: mingzi88066
Section: Utilities
EOF

# --- 打包 ---
# mktemp 目录默认 700，dpkg-deb 会原样打包；改成全局可读可进入
chmod 755 "$stage"
find "$stage" -type d -exec chmod 755 {} +
find "$stage" -type f -exec chmod 644 {} +
chmod 755 "$appdir/$APP_NAME"
dpkg-deb -b --root-owner-group "$stage" "$APELIN_PACKAGE_DIR/"
echo "done: $(ls "$APELIN_PACKAGE_DIR")"
