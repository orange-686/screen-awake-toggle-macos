# 屏幕常亮开关

一个极简的原生 macOS SwiftUI 小应用，用来一键开启或取消“永不熄屏”。

它只依赖 macOS 自带能力，不需要第三方库，不需要付费开发者签名，也不需要手动拖拽创建桌面快捷方式。

## 功能

- 显示当前状态：
  - `当前状态：已开启常亮`
  - `当前状态：未开启`
- 点击“开启永不熄屏”后，启动系统自带命令 `/usr/bin/caffeinate -d -i`
- 点击“取消永不熄屏”后，结束当前 app 管理的 `caffeinate` 进程
- 关闭 app 时自动清理自己启动的后台进程，避免残留
- 再次打开 app 时，会根据保存的 PID 状态恢复显示，避免重复堆积多个 `caffeinate`
- 构建完成后自动在桌面创建一个名为 `屏幕常亮开关` 的 Finder 别名

## 适用环境

- macOS 13 及以上
- 已安装 Xcode 或可用的 Apple Swift 工具链

## 快速开始

```bash
git clone https://github.com/orange-686/screen-awake-toggle-macos.git
cd screen-awake-toggle-macos
./build.sh
```

执行完成后会得到：

- App：`dist/屏幕常亮开关.app`
- 桌面别名：`~/Desktop/屏幕常亮开关`

## 直接下载

如果你不想自己编译，可以直接从 GitHub Releases 下载打包好的 zip：

- Releases: <https://github.com/orange-686/screen-awake-toggle-macos/releases>

下载后解压，再双击 `.app` 即可运行。

## 构建说明

在项目根目录执行：

```bash
./build.sh
```

脚本会自动完成这些事情：

- 优先切换到完整 Xcode 工具链
- 使用系统自带的 Swift 工具链编译 Release 版本
- 将可执行文件手工打包成 `.app`
- 输出到 `dist/屏幕常亮开关.app`
- 自动在桌面创建一个名为 `屏幕常亮开关` 的可双击别名

## 运行方式

可以使用任一方式运行：

- 双击桌面别名：`~/Desktop/屏幕常亮开关`
- 直接打开 app：`dist/屏幕常亮开关.app`

也可以命令行打开：

```bash
open "./dist/屏幕常亮开关.app"
```

## 删除桌面快捷方式

在项目根目录执行：

```bash
./scripts/remove_desktop_alias.sh
```

默认会删除：

```text
~/Desktop/屏幕常亮开关
```

## 项目结构

```text
screen-awake-toggle-macos/
├── build.sh
├── Package.swift
├── README.md
├── Support/
│   └── Info.plist
├── scripts/
│   ├── create_desktop_alias.sh
│   └── remove_desktop_alias.sh
└── Sources/
    └── ScreenAwakeToggle/
        ├── ContentView.swift
        ├── KeepAwakeManager.swift
        └── ScreenAwakeToggleApp.swift
```

## 实现说明

- UI 使用 SwiftUI
- 进程管理集中在 `KeepAwakeManager.swift`
- 使用 PID 文件记录当前 app 管理的 `caffeinate` 进程
- 关闭 app 时会自动结束自己启动的后台进程
- 不使用任何第三方依赖
