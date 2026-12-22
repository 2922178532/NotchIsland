# 刘海岛 · NotchIsland

[English](README.en.md)

把文件、图片、文字和链接暂存在 Mac 屏幕顶部，切到目标应用再拖出来。听歌时，同一处可以显示 **QQ 音乐逐字歌词**。拖入文件或展开面板时，歌词会自动让位。

[![最新版本](https://img.shields.io/github/v/release/2922178532/NotchIsland?label=最新版本&color=black)](https://github.com/2922178532/NotchIsland/releases/latest)
[![CI](https://img.shields.io/github/actions/workflow/status/2922178532/NotchIsland/ci.yml?branch=main&label=CI&color=black)](https://github.com/2922178532/NotchIsland/actions/workflows/ci.yml)
![平台](https://img.shields.io/badge/平台-macOS%2014%2B-black)
![架构](https://img.shields.io/badge/架构-Universal%20(arm64%20%2B%20x86__64)-black)
[![许可证](https://img.shields.io/badge/许可证-MIT-black)](LICENSE)

**[下载最新版本 →](https://github.com/2922178532/NotchIsland/releases/latest)**　[安装与首次使用](#快速开始)

<div align="center">
  <img src="docs/images/expanded.png" width="760" alt="刘海岛展开面板，按文件、图片、文本筛选，底部把手可批量拖出">
</div>

**[文件中转](#文件中转) · [QQ 音乐歌词](#qq-音乐歌词) · [剪贴板历史](#剪贴板) · [菜单栏与功耗](#菜单栏与功耗) · [数据与隐私](#数据与隐私)**

## 快速开始

1. 从 [GitHub Releases](https://github.com/2922178532/NotchIsland/releases/latest) 下载通用版 `.dmg`。升级前先退出旧版，再把「刘海岛」拖到「应用程序」文件夹。
2. 打开刘海岛。从访达拖一个文件到屏幕顶部中央，松手暂存。切到邮件或聊天窗口，按 `⌃⌥Space` 展开面板，把卡片拖进输入框。
3. 点击菜单栏的托盘图标或面板右上角的齿轮，可以切换拖入方式、开启剪贴板自动收存和 QQ 音乐歌词。

支持 **macOS 14 及以上版本**，安装包包含 Apple 芯片和 Intel 两种架构。没有物理刘海时，入口位于屏幕顶部中央。若 macOS 阻止首次打开，请先确认下载来源，参阅 [Apple 的打开说明](https://support.apple.com/zh-cn/guide/mac-help/mh40616/mac)。

## QQ 音乐歌词

[从 v1.1.0 起](https://github.com/2922178532/NotchIsland/releases/tag/v1.1.0)，在设置里勾选 **显示 QQ 音乐歌词**，再用 QQ 音乐播放歌曲即可。默认关闭，重启后保留选择，无需开启 QQ 音乐自己的桌面歌词。

<div align="center">
  <img src="docs/images/lyrics.png" width="370" alt="橙色逐字歌词示例，唱到的字上浮并提亮">
  <img src="docs/images/controls.png" width="370" alt="悬停歌词条后显示上一首、暂停或播放、下一首">
</div>

| 想做什么 | 操作 |
| --- | --- |
| 暂停、继续或切歌 | 鼠标移到歌词上，点击对应按钮。移开后恢复歌词 |
| 换颜色或调整柔光 | 右键歌词条，选预设色或自定义颜色。「玻璃散射」可选关闭、轻柔、标准或浓郁 |
| 歌词偏快、偏慢或版本不对 | 打开「歌词设置」，每次提前或延后 0.5 秒，也可重置偏移、重新匹配 |
| 听歌时取文件或看功耗 | 鼠标从歌词向上移到刘海，或按 `⌃⌥Space`。面板收起后歌词恢复 |

匹配 Live 版本时会核对演唱会专辑和时长。有逐字或逐词时间标记时，歌词会随演唱上浮、提亮，柔光跟着当前歌词移动。只有逐行时间时按行切换，找不到歌词时显示歌名和歌手。歌词匹配需要联网，详见[数据与隐私](#数据与隐私)。

## 文件中转

| 操作 | 效果 |
| --- | --- |
| `⌃⌥Space` | 展开或收起刘海岛 |
| `⌃⌥C` | 存入当前剪贴板内容并展开面板 |
| 持续拖动约 0.35 秒 | 出现接收卡。拖进卡片后松手即可存入 |
| 悬停卡片约 0.3 秒 | 预览文字、图片或文档。不支持预览的文件显示图标 |
| 双击或右键卡片 | 双击打开。右键可查看到期时间、复制、在访达中显示或移除 |
| 拖动单张卡片 | 文件和图片以副本拖出。单独拖动文本或链接卡片时可直接插入文字或网址 |
| 拖动底部把手 | 一次拖出当前分类里的全部文件，岛内的副本仍保留 |

**不想每次拖到屏幕顶部？** 在「拖入接收入口」中选择「光标旁悬浮卡」。卡片出现后会留在原位，移入即可松手。如果习惯从顶部收存，选择「刘海下拉色卡」。两种入口都只在实际拖拽时出现。

<details>
<summary><b>更多界面细节</b></summary>

面板右上角依次是功耗徽章、复制全部、清空、固定展开、设置、收起。点**图钉**可以让面板保持展开，鼠标移开也不收起。

刘海岛里同时存在两种以上类型的内容时，面板上方会出现**分类筛选**（全部 / 文件 / 图片 / 文本），底部的「取走全部」把手会跟随当前筛选。

快捷键用 Carbon 注册，不需要「辅助功能」权限。如果组合已被别的程序占用，菜单里对应项会标注「快捷键被占用」。想更换，改 `Sources/NotchIsland/Core/HotKeyManager.swift` 末尾的两个 `Shortcut` 定义即可。

</details>

## 剪贴板

只想保存当前这一条时，复制后按 `⌃⌥C`。要连续收集素材，打开 **自动收存剪贴板内容**（默认关闭）。新复制的文件、截图、文本和链接会变成可拖出的卡片。右键单张卡片可复制内容，右上角的复制按钮会把全部暂存项作为文件复制到剪贴板。

自动收存会跳过标记为私密或临时的内容、连续重复的内容和刘海岛自己的暂存目录。每次最多收存 10 个文件。开启前的剪贴板内容不会补录。

## 菜单栏与功耗

展开面板，在「刘海下」一行找回被遮挡的菜单栏图标。点击右上角的功耗徽章，查看剩余续航、应用耗电排行和最近 24 小时的功耗变化。

<details>
<summary><b>菜单栏设置项</b></summary>

点菜单栏的托盘图标或面板上的齿轮即可打开设置。

- **保存期限（到期自动删除）** 可选 1、3、7、14、30 天或一直保留，默认 7 天。应用会在启动、唤醒和运行期间清理过期内容。
- **清空前二次确认** 默认开启。在面板内点击清空后，须在 3 秒内再次确认。从菜单清空时会弹出确认框。
- **显示 QQ 音乐歌词** 开启后显示「歌词设置」，可调整时间偏移、颜色和散射强度。
- **悬停展开延迟** 可选立即、0.1、0.25、0.5 或 1 秒，默认 0.25 秒。
- **空闲时显示** 默认收起，也可选择常显功耗。歌词显示期间，功耗和文件数仍可在展开面板中查看。
- **拖入接收入口** 可选「刘海下拉色卡」或「光标旁悬浮卡」。
- **自动收存剪贴板内容** 默认关闭，支持文件、图片、文本和链接。
- **存入提示音** 有九种系统音效可选，也可关闭，默认「叮 · Tink」，选中即试播。
- **显示被刘海挡住的图标** 默认开启，需授予辅助功能权限。
- **重新显示「不再显示」的图标** 会清空你右键排除过的图标名单。
- **全屏应用时隐藏** 默认开启。用快捷键或菜单可以临时呼出面板。若系统菜单栏设为自动隐藏，此选项不生效。
- **开机时自动启动** 要求应用位于「应用程序」文件夹。
- **移动到「应用程序」文件夹** 会复制应用并重启，完成后此项自动隐藏。

</details>

<details>
<summary><b>被刘海挡住的菜单栏图标</b></summary>

展开面板的「刘海下」一行会列出所有被刘海吞掉的状态栏图标（含控制中心模块）：

- **左键**：等同于点击菜单栏上的原图标——岛先收起让出屏幕顶部，该图标的菜单原地弹出，全程不会移动你的鼠标。
- **右键**：弹出操作菜单（打开菜单 / 激活应用 / 退出应用 / 不再显示此图标）。「退出」对图标看不见的后台应用尤其有用。
- **实时状态**：电量、功耗、温度这类以数字开头的状态文字（例如功耗计的「12.3 W」）会直接显示在图标旁边，其余信息悬停查看。

几点说明：

- 第三方应用被吞掉后，系统会把它的图标窗口清零，所以这里显示的是应用图标而不是菜单栏里的原样图标，不影响点击。
- 应用自身的右键菜单无法转发：被吞的图标在系统里没有有效屏幕位置，辅助功能层也只暴露「按下」这一个动作。
- 扫描在后台并发进行（每个进程 250ms 超时），实测几十个应用约 1 秒完成，期间显示「正在扫描菜单栏…」。

</details>

<details>
<summary><b>功耗监测</b></summary>

功耗部分整合自 MIT 协议的 [JuiceFlow](https://github.com/imadhy/juice-flow)（中文版见 [JuiceFlow-Chinese](https://github.com/2922178532/JuiceFlow-Chinese)），去掉了自更新和独立菜单栏入口。

- **悬停刘海**：未显示歌词时，岛下沿显示当前系统功耗（读取 SMC 的 `PSTR` / `PPBR` 传感器，无需任何权限）和暂存的文件数。
- **仪表盘**：点岛上的功耗徽章打开，包含电量环、剩余续航估计、能耗影响排名、24 小时历史、今日耗电排行。
- **精确模式**：可在仪表盘里开启 Apple 官方 `powermetrics` 测量（真实瓦数、GPU、系统进程）。首次开启需输入一次管理员密码，创建一条**仅限 powermetrics** 的 sudo 规则，之后不再询问；设置里可以随时移除该规则。
- **告警**：用电池时某个应用持续异常耗电会收到通知，灵敏度在「功耗监测设置…」里调。
- 电池读数每 3 秒一次（IOKit，开销极小）；进程采样在仪表盘关闭后自动降为 30 秒一档。

</details>

## 数据与隐私

文件中转、剪贴板和功耗记录保存在本机，不会发送到歌词服务。应用没有遥测或自动更新检查。

**仅开启歌词时**，刘海岛会在本机读取 QQ 音乐的播放信息，向 QQ 音乐查询曲名、歌手或专辑，按歌曲 ID 向 [ITAPI](https://itapi.top/docs/QQMusicLyric/) 和 [AMLL](https://github.com/amll-dev/amll-ttml-db) 请求 QRC 或 TTML 歌词。服务可据此识别曲目。关闭开关后停止读取播放状态和查询歌词。

<details>
<summary><b>权限说明</b></summary>

暂存文件、使用快捷键和查看歌词都无需授予辅助功能权限。

| 权限 | 何时需要 |
| --- | --- |
| 辅助功能 | 操作被刘海遮挡的菜单栏图标，或通过歌词条控制中文版 QQ 音乐 |
| 屏幕录制 | 可选，用于显示控制中心模块的实际图标。未授权时使用应用图标 |
| 通知 | 可选，用于异常耗电告警 |
| 管理员授权 | 可选，开启功耗精确模式时为 `powermetrics` 配置专用规则 |

</details>

### 本机数据位置

```
~/Library/Application Support/NotchIsland/
├── index.json          # 暂存内容的元数据
└── Items/<UUID>/<原文件名>

~/Library/Application Support/JuiceFlow/
└── history.sqlite      # 功耗历史
```

拖入的文件会被**复制**一份到这里，所以原文件后续被移动或删除都不影响刘海岛里的副本。相应地，刘海岛里的内容会占用磁盘空间，默认 7 天后自动清理。菜单里的「打开暂存文件夹」可以直接查看。

如果开了[自动收存剪贴板](#剪贴板)，你复制的内容也会写进同一个目录。程序会遵守 macOS 的 `ConcealedType` / `TransientType` 约定跳过密码管理器的内容，但请注意，**未被来源应用正确标记的敏感文本仍会以明文落盘**——如果你经常复制密码、密钥或令牌，建议让这个开关保持关闭（默认就是关的）。

## 已知限制

- 预编译包是通用二进制，但 Intel 机型只经过交叉编译，未在实机上验证。
- 液态玻璃需要 macOS 26 或以上版本。歌词覆盖范围和匹配效果取决于歌词源、播放器与系统媒体接口。
- 应用不会自动更新。请从 [Releases](https://github.com/2922178532/NotchIsland/releases/latest) 下载新版。更换签名后，部分权限可能需要重新授权。
- 遇到问题欢迎提 [Issue](https://github.com/2922178532/NotchIsland/issues)。反馈歌词问题时，附上歌曲名、歌手、专辑及具体版本有助于复现。

## 开发与排查

<details>
<summary><b>从源码构建</b></summary>

运行需要 macOS 14 或更高版本。从源码构建请使用带 macOS 26 或更新 SDK 的 Xcode 或命令行工具，以便编译液态玻璃界面。

```bash
git clone https://github.com/2922178532/NotchIsland.git
cd NotchIsland
./build.sh                 # 产物在 dist/刘海岛.app
open dist/刘海岛.app
```

首次打包时，脚本会下载固定版本的 [MediaRemoteAdapter](https://github.com/ungive/mediaremote-adapter) 源码并校验 SHA-256，后续构建可使用本地缓存。请运行打包后的应用测试歌词，单独执行 `swift build` 不会打包此组件。

`./build.sh debug` 可以构建调试版本。默认只编译本机架构，加环境变量可以打通用二进制（arm64 + x86_64，编译时间约翻倍）：

```bash
NOTCHISLAND_UNIVERSAL=1 ./build.sh
```

若要用自己的开发者证书签名，设置环境变量后再构建：

```bash
NOTCHISLAND_SIGN_IDENTITY="Developer ID Application: 你的名字 (TEAMID)" ./build.sh
```

本机反复构建时，可以将固定证书的名称或指纹写入 `.local-signing-identity`（一行文本，已被 Git 忽略）。后续本机构建自动使用它，环境变量优先，CI 忽略此文件。证书不可用时构建会失败，不会静默退回 ad-hoc。Apple Development 证书适用于本机开发；公开分发应使用 Developer ID Application 签名及公证。

运行测试，覆盖拖放、暂存、歌词时间轴、Live 版本匹配与功耗解析。

```bash
swift test
```

</details>

<details>
<summary><b>排查</b></summary>

查看程序识别到的刘海参数是否正确：

```bash
"/Applications/刘海岛.app/Contents/MacOS/NotchIsland" --diagnose
```

会打印每块屏幕的尺寸、安全区域，以及计算出的岛依附矩形。

想在不移动鼠标的情况下看展开效果，或确认快捷键是否注册成功：

```bash
NOTCHISLAND_AUTOEXPAND=1 NOTCHISLAND_DEBUG=1 "/Applications/刘海岛.app/Contents/MacOS/NotchIsland"
```

状态栏图标识别不对时，用这两个诊断脚本查看系统的真实状态（需要在有辅助功能权限的终端里运行）：

```bash
swift scripts/menubar-diagnose.swift   # 窗口层面：哪些状态栏窗口不在屏幕上
swift scripts/ax-diagnose.swift        # 辅助功能层面：各应用状态栏项的位置
```

改了 `scripts/make-icon.swift` 之后重新生成应用图标：

```bash
swift scripts/make-icon.swift
```

</details>

<details>
<summary><b>代码结构</b></summary>

主程序用 Swift Package Manager 构建。歌词播放信息读取组件随应用一起打包。

```
Sources/NotchIsland/
├── Lyrics/         QQ 音乐播放状态、歌词匹配、显示与控制
├── App/            程序入口、菜单栏、全局快捷键、定时清理
├── Core/
│   ├── ScreenGeometry.swift    刘海位置与尺寸的识别
│   ├── NotchModel.swift        岛的状态、尺寸与窗口几何
│   ├── Preferences.swift       偏好设置
│   └── HotKeyManager.swift     全局快捷键
├── Window/
│   ├── NotchPanel.swift            无边框浮动面板
│   ├── NotchWindowController.swift 鼠标跟踪、状态切换、全屏让位
│   └── DropContainerView.swift     接收拖入的内容
├── Shelf/
│   ├── ShelfStore.swift         暂存文件的存储、元数据与过期清理
│   ├── PasteboardImporter.swift 粘贴板内容解析（拖入与快捷键共用）
│   └── ClipboardWatcher.swift   剪贴板自动收存
├── MenuBar/
│   ├── MenuBarItemMonitor.swift    扫描被刘海吞掉的状态栏图标
│   └── MenuBarPermissions.swift    辅助功能 / 屏幕录制权限
├── Power/
│   └── PowerCenter.swift   功耗服务容器与仪表盘窗口
├── JuiceFlow/      整合自 JuiceFlow 的功耗监测（SMC、进程采样、历史、告警、界面）
└── UI/             SwiftUI 界面

Tests/NotchIslandTests/  单元测试，覆盖拖放、暂存、歌词和功耗解析
```

文件拖入优先于歌词。识别到外部拖拽时，歌词和播放按钮就会隐藏，接收卡稍后出现。拖拽结束并且面板收起后，歌词才会恢复。

</details>

## 计划中

- 快捷键组合支持在界面里自定义
- 暂存项手动排序与分组

## 参与开发

欢迎提 Issue 和 PR，开发环境、代码风格与提交要求见 [CONTRIBUTING.md](CONTRIBUTING.md)。

不确定是不是 bug、想问怎么用，或者有还没成形的想法，都可以去[讨论区](https://github.com/2922178532/NotchIsland/discussions)聊。

## 致谢

QQ 音乐播放状态读取使用 [MediaRemoteAdapter](https://github.com/ungive/mediaremote-adapter)。感谢 [AMLL 歌词库](https://github.com/amll-dev/amll-ttml-db) 的逐词歌词贡献者。

功耗监测部分移植自 [Imad El Hitti](https://github.com/imadhy) 的 [JuiceFlow](https://github.com/imadhy/juice-flow)，
该项目以 MIT 协议发布，版权归原作者所有。`Sources/NotchIsland/JuiceFlow/` 下的代码即来源于此。

## 许可证

NotchIsland 本身以 [MIT](LICENSE) 协议发布。项目包含的第三方代码及其原始许可证见
[THIRD-PARTY-LICENSES.md](THIRD-PARTY-LICENSES.md)。
