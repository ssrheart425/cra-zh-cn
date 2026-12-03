# 贡献说明

这个仓库维护中文本地化层及可选的顶部布局。请围绕已有版本修正翻译，版本升级应作为独立变更审查。开发和界面测试使用独立资料目录，不读取或重置用户的日常浏览器资料。

## 修正译文

1. 在 `translations/zh-Hans.json` 找到对应的 `path`、`line` 和 `text`，修改 `translation`。
2. `⟦0⟧` 等是原始 Swift 插值，必须保留且仅出现一次；允许调整顺序。不要改动源码位置、原文或表达式。
3. 同步检查 `translations/static.json` 中的同一原文。它用于设置索引等在显示时才本地化的内容。专有名称通常保留原文。
4. 运行 `python3 tools/render.py` 更新生成的查找表，然后运行 Python 测试。
5. 对干净的上游目录应用补丁，构建应用，检查受影响的界面和中英文行为。

`overlay/Packages/CraCore/Sources/CraCore/CraL10n.swift` 中的字典由生成器维护；文件上半部分为语言解析逻辑。不要只改生成的字典而遗漏翻译源。

## 升级上游版本

不能只改版本号或关闭校验。需要重新提取 AST、逐项匹配并审阅原文、更新 SHA-256、检查集成补丁，再执行构建和回归测试。

提取工具使用 Xcode 自带 SwiftSyntax：

```bash
swift_host="$(xcode-select -p)/Toolchains/XcodeDefault.xctoolchain/usr/lib/swift/host"
mkdir -p .work
xcrun swiftc -I "$swift_host" -L "$swift_host" -Xlinker -rpath -Xlinker "$swift_host" tools/extract.swift -o .work/extract
.work/extract /path/to/clean/cra > .work/all-strings.json
```

提取结果包含日志、协议键、测试入口、脚本和资源名，不能全部翻译。只将已核对调用位置的用户界面字符串加入目录。当前 `tools/apply.py` 仅支持普通单行 Swift 字符串；原始字符串和多行源码需要另行实现并验证。

## 集成补丁

`translations/integration.json` 是少量精确匹配的源码修改：语言选择、设置搜索、数据目录隔离、应用标识信息，以及独立测试对语言模块的引用。每个替换目标必须恰好出现一次。

上游部分测试逐文件调用 `swiftc`，所以这些编译命令必须包含实际的 `CraL10n.swift`；不要用测试桩替代生产语言逻辑。英文回归通过 `CRA_INTERFACE_LANGUAGE=en` 运行，中文行为测试单独运行。

## 顶部布局

`features/top-layout.json` 在本地化集成补丁之后应用，目标文件同样需要在 `upstream.json` 中登记原版 SHA-256。新增 Swift 文件放在 `overlay/` 中；不得直接修改工作目录后遗漏仓库中的补丁或覆盖文件。

`BrowserLayout` 持久化为 `AppSettings.browserLayout`，缺省和未知值均回退到侧栏。窗口分别保存侧栏、顶部布局的侧栏显示状态，并记录已打开的固定标签 ID。标签页、收藏、空间和个人资料继续使用上游数据模型；关闭固定标签只从打开列表移除，不删除书签。新增布局偏好不进入上游使用统计。

`CraTopChromeView` 复用原生地址栏，在两侧添加标签栏和书签栏；`ShellView` 为它预留高度，网页全屏时不预留。原生窗口标题栏的安全区域由顶部容器自行处理，避免裁切标签。

修改后应检查旧配置兼容、切换与重启、关闭/重新打开书签、多个空间、分屏和全屏。基础验证命令（在应用补丁后的上游目录运行）：

```bash
CRA_INTERFACE_LANGUAGE=en bash scripts/test.sh
CRA_INTERFACE_LANGUAGE=zh-Hans swift test --package-path Packages/CraCore \
  --filter 'BrowserLayoutTests|CraChineseLocalizationTests'
```

已知的上游图标渲染失败和实测范围记录在 [验证记录](docs/VALIDATION.md)，不得把存在失败的回归描述成全部通过。
