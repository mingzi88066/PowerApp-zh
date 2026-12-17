# PowerApp 中文版（powerapp-zh）

Dave1482/PowerApp 7.0 的简体中文汉化改造版，适配 roothide 越狱，以外部构建方式打包。

## 项目布局

- `PowerApp/` — 上游源码（Objective-C，Xcode 工程结构）。`main.m`、`AppDelegate.m`、`ViewController.m`、`SettingsViewController.m`、`ChangelogViewController.m`、`DTCustomTextView.*`、`UITextView+Bold+Italic+Color.*`、`DTLockDevice.c` 为全部编译单元。
- `PowerApp/UIBuilder.h/.m` — 本项目新增：用代码重建原 `Base.lproj/Main.storyboard` 的三个界面（主界面 / 设置 / 更新日志）。设备上没有 actool/ibtool，storyboard 不参与构建，`Info.plist` 的 `UIMainStoryboardFile`/`UILaunchStoryboardName` 在打包时移除（用 python3 plistlib 处理）。
- `apelin/build.sh` — 外部构建脚本，由 `apelin_project_build` 运行（`apelin-project.json` 的 `external` 成员声明）。不要用 shell_run 直接跑它（缺 Apelin 环境变量会立即退出）。
- `PowerApp/cLog.txt` — 更新日志文本，已翻译为中文；`ChangelogViewController` 用正则 `Version \d+\.\d…:` 加粗版本行，翻译时保留了 `Version x.y:` 格式。
- `PowerApp/Info.plist` — 含 `$(…)` Xcode 变量，构建脚本用 sed 替换后写入 .app；主屏幕快捷操作标题已中文化。

## 构建

`apelin_project_build`（debug 用于验证编译，release/分发生成用对应配置）运行 `apelin/build.sh`：

1. clang 逐个编译源文件：`-fobjc-arc -fmodules`，部署目标 14.0；roothide 只编 arm64e，rootless 编 arm64+arm64e 后 `lipo` 合并。框架：UIKit、Foundation、CoreFoundation、CoreGraphics、QuartzCore、SpringBoardServices、GraphicsServices（私有框架在 SDK 的 PrivateFrameworks 下，`-F$SDKROOT/...` 可找到；代码里通过 dlopen 加载 SpringBoardServices，链接只为解析符号）。
2. `ldid -S` 伪签名可执行文件。
3. 资源直接拷贝（无 asset catalog 编译）：图标、AltIcons、快捷操作/设置页图片、cLog.txt、devices.plist。
4. `DEBIAN/control`：包 `com.mingzi88066.powerappzh`，版本 7.1，Architecture 取 `$APELIN_ARCHITECTURE`（roothide 为 iphoneos-arm64e）。
5. 打包前把 staging 目录权限改为 755/644（mktemp 默认 700，否则 mobile 用户无法读取安装后的文件），`dpkg-deb -b --root-owner-group` 输出唯一一个 .deb 到 `$APELIN_PACKAGE_DIR`。

安装路径：`/Applications/PowerApp.app`（roothide 上由路径重定向落到 jbroot 前缀下）。

## 运行时要点

- 代码里的路径 `/Applications/…`、`/usr/lib/libsubstitute.dylib`、`/var/mobile/Library/Preferences/…` 等都是系统路径或安装路径，roothide 的路径重定向在运行时兼容，无需也不应改写成 jbroot 绝对路径。
- `main.m` 通过 dlopen `/usr/lib/libjailbreak.dylib` 做 platformize/setuid 修复，roothide 同样提供该库。
- 应用需要 root 权限执行 `kill 1`、`halt` 等命令，安装后由越狱环境的 uicache/plist 机制赋予；本包未内置 launchd plist。

## 已完成的改造（相对上游 7.0）

- 删除首次启动提示（`didFirstLaunch`/`showInfo`）与联网检查更新（`updateCheckWithKeyInfo`，含 github.dave1482.com 请求），启动直接进主界面；`ViewController.h` 移除相应成员。
- 全部用户可见文本中文化：主界面按钮、所有 UIAlertController、设置页（分区标题/行/分段控件/图标名/页脚）、应用信息弹窗、更新日志 cLog.txt、Info.plist 快捷操作标题。
- storyboard → `UIBuilder.m` 代码构建界面。

## 注意

- 修改 `cLog.txt` 时保留 `Version x.y:` 行格式，否则版本加粗失效。
- 本包尚未安装到设备（构建成功但未部署）；安装用 `apelin_package_install`。
