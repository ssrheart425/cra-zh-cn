# Cra 简体中文社区版

为 [Cra](https://github.com/VictorKildahl/cra) 的 macOS 原生界面提供简体中文，并可切回英文。当前对应 **Cra v0.1.62**；这是独立的社区本地化项目，与原作者没有隶属关系。

Cra 的菜单、侧栏和设置使用 Swift / AppKit / SwiftUI 实现，网页扩展无法完整修改它们。本项目提供经过版本校验的源码补丁和构建工具，生成独立的 **Cra 中文版.app**。

## 下载安装（无需 Python 或 Xcode）

从 [GitHub Releases](https://github.com/ssrheart425/cra-zh-cn/releases) 下载 **`Cra-Chinese-0.1.62-zh.1-macos-arm64.dmg`**，打开后把 **Cra 中文版** 拖到 **Applications（应用程序）**，再从应用程序中启动。

- 这是编译好的完整应用，包含浏览器引擎；不需要安装 Python、Xcode 或原版 Cra。
- 当前安装包适用于 **Apple 芯片 Mac（arm64）**。最低系统要求为 macOS 14，实机验证环境为 macOS 26.2；暂不提供 Intel 包。
- 请下载 `.dmg` 附件；GitHub 自动提供的 `Source code` 是供开发者使用的源码。
- 当前包是 **临时签名、未经 Apple 公证的社区预览版**，首次打开可能被 macOS 拦截。确认下载来源和校验值后，可参考 [Apple 的打开说明](https://support.apple.com/zh-cn/102445)，由你在「系统设置 → 隐私与安全性」中决定是否允许打开。
- 同一 Release 附有 `SHA256SUMS.txt`，用于验证下载文件是否完整；校验值不等同于 Apple 公证。

## 当前覆盖

- 161 个源文件中的 2,407 处字符串表达式，包含 1,837 种原文。
- 主菜单、侧栏、标签页、空间、资料库、设置、快捷键说明、首次使用引导和常用对话框。
- 权限提示、导入提示、扩展程序相关界面、Boost、画板、网页翻译控件及辅助功能标签。
- 设置搜索同时支持中文和英文关键词；中文关键词可匹配词组中间。
- 在「**设置 → 通用 → 界面语言**」选择简体中文或 English，重启生效。

数量表示已收录的源码表达式，**不代表整个浏览器 100% 汉化**。Chromium 自带页面、第三方扩展、网页内容、在线帮助、部分底层错误和开发诊断信息不在本项目的完整翻译范围内。具体边界见 [翻译规范与范围](docs/TRANSLATION.md)。

## 从源码构建（仅开发者需要）

需要 macOS、Git、Python 3，以及已完成首次初始化的完整 Xcode。当前验证环境为 Apple silicon / Xcode 26.6；Intel 构建尚未验证。

```bash
git clone https://github.com/ssrheart425/cra-zh-cn.git
cd cra-zh-cn
python3 tools/build.py --base-app /Applications/Cra.app
```

`--base-app` 必须是 **0.1.62**，仅只读复用其 Chromium 引擎，原应用不会被修改。如果没有对应版本，可以省略该参数，由上游构建脚本下载所锁定的引擎：

```bash
python3 tools/build.py
```

输出在 `dist/Cra 中文版.app`，可用 Finder 拖入「应用程序」。构建工具要求工作目录和输出位置不存在；再次构建时请指定新的位置，例如：

```bash
python3 tools/build.py --work-dir .work/build-2 --output 'dist/Cra 中文版 2.app'
```

默认使用临时签名。要提供经过 Apple 验证的安装体验，发布者需要自己的 Developer ID 证书并完成公证。本项目目前如实提供未公证的社区预览包，包含对应许可声明。维护者打包方式见 [发布说明](docs/RELEASING.md)。

## 与原版并存

| 项目 | 中文社区版 |
| --- | --- |
| 应用标识 | `io.github.ssrheart425.cra.zh` |
| 默认数据目录 | `~/Library/Application Support/CraChinese` |
| 界面偏好 | 独立于原版；默认简体中文 |
| 自动更新 | 关闭上游更新源；从本项目获取新版 |

首次启动会显示独立的引导流程。不会自动读取或迁移原版资料；需要的数据可通过应用中的导入功能迁移。卸载应用不会删除资料目录。

这是重新构建的应用，不能继承原版的签名权限。默认构建不具备原版的 iCloud 同步 / 通行密钥授权，也不配置 Google Safe Browsing API 密钥。这些能力依赖发布者自己的授权和配置，参见 [上游发布说明](https://github.com/VictorKildahl/cra/blob/v0.1.62/docs/release.md)。不要将本项目理解成只改了原版显示语言的官方签名包。

## 如何保证翻译不改坏功能

1. 上游版本和提交锁定在 [upstream.json](upstream.json)，修改前逐文件校验 SHA-256；不支持的版本会停止。
2. SwiftSyntax 提取字符串位置，补丁只修改已审阅的表达式。保留原英文分支，以及插值中的网址、域名、文件名和数量。
3. 中文按句子翻译；英语复数和语法片段仅在明确审阅的例外中省略。不会对二进制或整个源码进行全局文字替换。
4. 原始枚举值、偏好键、文件格式、网络协议和自动化接口标识保持稳定；设置索引保留原始英文生成规则。
5. 运行翻译校验、英文回归测试和中文行为测试，并实机检查显示效果。记录见 [验证说明](docs/VALIDATION.md)。

```bash
python3 -m unittest discover -s tests -v
python3 tools/render.py --check
```

应用补丁到一个干净的 v0.1.62 检出目录：

```bash
python3 tools/apply.py /path/to/cra --check
python3 tools/apply.py /path/to/cra
CRA_INTERFACE_LANGUAGE=en /path/to/cra/scripts/test.sh
CRA_INTERFACE_LANGUAGE=zh-Hans swift test --package-path /path/to/cra/Packages/CraCore --filter CraChineseLocalizationTests
```

## 参与改进

提交漏译或语义问题时，请附上应用版本、操作路径、英文原文和预期中文。不要提交含隐私数据的截图或浏览器资料目录。修改方法见 [贡献说明](CONTRIBUTING.md)。

本地化代码与译文使用 MIT 许可证；所包含的上游源码片段保留 Victor Kildahl 的 MIT 版权声明。Chromium、Sparkle、字体、图标等依赖仍使用各自的许可证，见 [NOTICE](NOTICE)。
