<p align="center">
  <img src="docs/assets/cra.svg" alt="Cra" width="112" height="112">
</p>

<h1 align="center">Cra 中文版</h1>

<p align="center">
  为 Cra 的 macOS 原生界面带来简体中文。<br>
  菜单、设置和常用提示中文化，支持切回 English。
</p>

<p align="center">
  <a href="https://github.com/ssrheart425/cra-zh-cn/releases/download/v0.1.62-zh.1/Cra-Chinese-0.1.62-zh.1-macos-arm64.dmg"><b>下载 macOS 版</b></a> ·
  <a href="https://github.com/ssrheart425/cra-zh-cn/releases">版本说明</a> ·
  <a href="#界面预览">界面预览</a> ·
  <a href="#安装">安装指南</a> ·
  <a href="https://github.com/ssrheart425/cra-zh-cn/issues">反馈问题</a> ·
  <a href="https://github.com/VictorKildahl/cra">上游 Cra</a>
</p>

<p align="center">
  <a href="https://github.com/ssrheart425/cra-zh-cn/releases"><img alt="社区预览版本" src="https://img.shields.io/github/v/release/ssrheart425/cra-zh-cn?include_prereleases&amp;label=release"></a>
  <img alt="macOS 14+ · Apple silicon" src="https://img.shields.io/badge/macOS-14%2B%20%C2%B7%20Apple%20silicon-lightgrey">
  <a href="https://github.com/ssrheart425/cra-zh-cn/actions/workflows/catalog.yml"><img alt="本地化检查" src="https://github.com/ssrheart425/cra-zh-cn/actions/workflows/catalog.yml/badge.svg?branch=main"></a>
  <a href="LICENSE"><img alt="本地化源码：MIT" src="https://img.shields.io/github/license/ssrheart425/cra-zh-cn"></a>
</p>

<p align="center">
  <a href="docs/screenshots/browser-zh-CN.jpg"><img src="docs/screenshots/browser-zh-CN.jpg" alt="Cra 中文版主窗口：左侧显示中文收藏提示、个人空间与新标签页，右侧打开本项目的公开 README" width="760"></a><br>
  中文侧栏与收藏提示 · 网页为本项目的公开 README
</p>

[Cra](https://github.com/VictorKildahl/cra) 是使用侧栏管理标签页的原生 macOS 浏览器，提供空间、固定标签页、收藏、分屏等功能。本项目基于 **Cra v0.1.62**，为它的原生界面加入简体中文，并提供可直接安装的完整应用。

**当前发布：0.1.62-zh.1 · Apple 芯片 · 社区预览版。** 这是独立的社区本地化项目，与上游没有隶属关系。安装包尚未经过 Apple 公证。

## 安装

<p align="center">
  <a href="https://github.com/ssrheart425/cra-zh-cn/releases/download/v0.1.62-zh.1/Cra-Chinese-0.1.62-zh.1-macos-arm64.dmg"><b>↓ 下载 Cra 中文版 · Apple 芯片 Mac</b></a><br>
  完整 DMG 安装包，约 194 MB。无需 Python、Xcode 或预装原版 Cra。
</p>

1. 下载并打开 **`Cra-Chinese-0.1.62-zh.1-macos-arm64.dmg`**。
2. 将 **Cra 中文版.app** 拖入 **Applications（应用程序）**。
3. 从「应用程序」启动 **Cra 中文版**。更新已有中文版前，请先退出它。

系统要求为 **macOS 14 或更高版本、Apple 芯片（arm64）**；目前实机验证为 macOS 26.2，暂不提供 Intel 安装包。GitHub 的 `Source code` 附件是源码，普通使用者下载 `.dmg` 即可。

> **首次打开提示**
>
> 当前安装包使用临时签名，未经 Apple 公证，可能被 macOS 拦截。确认下载来源和校验值后，请由你决定是否按照 [Apple 官方说明](https://support.apple.com/zh-cn/102445)，在「系统设置 → 隐私与安全性」中允许打开。
>
> 同一 [Release](https://github.com/ssrheart425/cra-zh-cn/releases/tag/v0.1.62-zh.1) 附有 `SHA256SUMS.txt`，可用于核对下载完整性；校验值不等同于 Apple 公证。

## 界面预览

以下与页首图片均为 **Cra 中文版 0.1.62-zh.1 · macOS 26.2** 的实机截图。点击图片可查看原始尺寸。

**通用设置与界面语言**

查看中文设置分类、选项和说明；「界面语言」当前为「简体中文」，也可切回 English，重启后生效。

<p align="center">
  <a href="docs/screenshots/settings-zh-CN.jpg"><img src="docs/screenshots/settings-zh-CN.jpg" alt="Cra 中文版通用设置：简体中文界面语言、退出前提醒、预览设置及默认浏览器等选项" width="680"></a>
</p>

**直接用中文查找设置**

输入「标签页」，即可看到中文结果、所属设置分类和相关说明；选择结果后可跳转到相应选项。

<p align="center">
  <a href="docs/screenshots/settings-search-zh-CN.jpg"><img src="docs/screenshots/settings-search-zh-CN.jpg" alt="Cra 中文设置搜索：输入标签页后，显示标签页高度、标签页自动归档时间等中文结果及分类说明" width="680"></a>
</p>

截图展示的是浏览器自身的中文界面，网页内容仍由网站提供。截图来源与更新说明见 [截图说明](docs/screenshots/README.md)。

## 中文体验

目前收录 **2,407 处字符串表达式**，涉及 **161 个源文件、1,837 种原文**。

| 界面 | 已覆盖的主要内容 |
| --- | --- |
| 日常浏览 | 主菜单、侧栏、标签页、空间、收藏与资料库 |
| 设置 | 主要设置页、开关说明、快捷键说明及搜索结果 |
| 首次使用 | 引导流程、导入提示和常用对话框 |
| 权限与扩展 | 常用权限提示、扩展程序相关界面 |
| 页面工具 | Boost、画板、网页翻译控件及部分辅助功能标签 |
| 语言切换 | 简体中文 / English，重启后生效 |
| 设置搜索 | 同时支持中文、英文关键词；中文可匹配词组中间 |

在 **设置 → 通用 → 界面语言** 中切换语言。搜索设置时，可以直接输入「标签页高度」「侧栏」等中文关键词，再跳转到相应选项。

以上数量按源码表达式统计，**不代表整个产品 100% 汉化**。网页内容、第三方扩展、Chromium 自带页面、在线帮助，以及部分底层错误和开发诊断信息不属于完整翻译范围。界面语言切换也不会自动更改网站语言或用户输入。详见 [翻译规范与范围](docs/TRANSLATION.md)。

## 与原版共存

中文版安装为 **Cra 中文版.app**，使用独立的偏好设置和资料目录：

```text
~/Library/Application Support/CraChinese
```

原版应用及其数据不会被覆盖。首次启动中文版会出现独立的引导流程，不会自动迁移原版的标签页、登录状态或其他资料。卸载应用也不会自动删除上述资料目录。

## 版本与功能边界

| 项目 | 当前社区版状态 |
| --- | --- |
| 上游基础 | 固定为 Cra v0.1.62，并校验对应源码 |
| 支持平台 | macOS / Apple 芯片；未验证 Intel 与其他系统版本，不包含 iOS |
| 更新方式 | 从本项目 Releases 手动下载；上游自动更新源已关闭 |
| Apple 签名与公证 | 临时签名，未经 Apple 公证 |
| iCloud / 通行密钥 | 不继承原版的签名授权 |
| Google Safe Browsing | 当前未配置 API 密钥 |

这是重新构建的浏览器，部分依赖发布者身份、授权或密钥的能力与官方发行版不同。相关要求可查阅 [上游发布说明](https://github.com/VictorKildahl/cra/blob/v0.1.62/docs/release.md)。后续适配新版本时，会重新审阅译文、构建并验证，不直接把旧补丁套到未知版本上。

## 常用快捷键

| 快捷键 | 操作 |
| --- | --- |
| <kbd>⌘</kbd> <kbd>T</kbd> | 新建标签页，打开命令栏 |
| <kbd>⌘</kbd> <kbd>L</kbd> | 输入或编辑网址 |
| <kbd>⌘</kbd> <kbd>W</kbd> | 关闭当前标签页 |
| <kbd>⇧</kbd> <kbd>⌘</kbd> <kbd>T</kbd> | 恢复最近关闭的标签页 |
| <kbd>⌘</kbd> <kbd>D</kbd> | 固定或取消固定标签页 |
| <kbd>⌘</kbd> <kbd>S</kbd> | 显示或隐藏侧栏 |
| <kbd>⌘</kbd> <kbd>,</kbd> | 打开设置 |

这些是默认快捷键，可在 **设置 → 快捷键** 中调整。

## 翻译与验证

本项目按完整句子处理中文语序，统一「标签页」「空间」「个人资料」等术语；权限、删除和清理提示保留原有的对象与作用范围。动态网址、域名、数量和快捷键需要原样保留。

本地化修改锁定上游提交，并在应用前逐文件校验 SHA-256。只修改已审阅的字符串表达式，保留英文分支；原始枚举值、偏好键、文件格式和接口标识保持稳定。

Debug / Release 构建、中文专项测试、安装包完整性及本地化 CI 检查均已完成。完整英文回归中有 **1 项上游图标渲染测试失败**，在未修改的源码上也能复现，未隐藏或跳过它。具体环境、结果和未覆盖的内容见 [验证记录](docs/VALIDATION.md)。本地化 CI 徽章表示译文及补丁校验状态，不代表所有浏览器功能均已测试。

## 从源码构建

**以下步骤仅供开发者使用。** 普通使用者直接下载上面的 DMG。

需要 macOS、Git、Python 3 和完成首次初始化的完整 Xcode。当前验证环境为 Apple silicon / Xcode 26.6。

```bash
git clone https://github.com/ssrheart425/cra-zh-cn.git
cd cra-zh-cn
python3 tools/build.py
```

工具会获取固定版本的上游源码和引擎，应用补丁后生成 **`dist/Cra 中文版.app`**。如果本机已经安装了 **Cra 0.1.62**，也可以只读复用其引擎：

```bash
python3 tools/build.py --base-app /Applications/Cra.app
```

构建不会修改原应用。再次构建需要使用新的工作目录和输出位置，例如 `--work-dir .work/build-2 --output 'dist/Cra 中文版 2.app'`。

译文修改与源码升级见 [贡献说明](CONTRIBUTING.md)；DMG 打包、许可保留与签名要求见 [发布说明](docs/RELEASING.md)。

## 反馈与贡献

欢迎通过 [Issues](https://github.com/ssrheart425/cra-zh-cn/issues) 反馈漏译、歧义或排版问题。请注明 **中文版版本、操作路径、英文原文和建议译法**；截图请先遮挡私人信息。

也欢迎提交译文修订。开始前请阅读 [术语与翻译规范](docs/TRANSLATION.md) 和 [贡献说明](CONTRIBUTING.md)。

## 致谢与许可证

感谢 [Victor Kildahl 与 Cra 贡献者](https://github.com/VictorKildahl/cra) 提供浏览器、引擎集成与上游源码。页首图标来自上游 Cra，README 的组织方式参考了上游项目。

本地化代码与译文使用 [MIT 许可证](LICENSE)，包含的上游源码片段保留原版权声明。Chromium、Sparkle、字体、图标等依赖继续使用各自的许可证，详见 [NOTICE](NOTICE) 及安装包中的 `Licenses` 文件夹。

本项目是独立的社区本地化版本，不代表 Cra 官方，也不隶属于 The Browser Company。相关产品名称及商标属于各自权利人。
