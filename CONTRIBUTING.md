# 贡献说明

这个仓库维护中文本地化层，不跟踪或修改用户的浏览器数据。请围绕已有版本修正翻译，版本升级应作为独立变更审查。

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
