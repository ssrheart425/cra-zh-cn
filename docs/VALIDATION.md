# 验证记录

验证日期：2026-12-03。版本：`0.1.62-zh.1`。上游提交：`4eccff69225cf84c7ebde0daeedefacc11e210dc`。

环境：Apple silicon、macOS 26.2、Xcode 26.6（17F113）、Apple Swift 6.3.3。未验证 Intel、其他 macOS 版本和 iOS。

## 翻译与构建

- 2,407 处表达式、161 个文件、1,837 种原文，其中 182 处包含 Swift 插值。
- 9 项 Python 校验通过：占位符完整性、重复/遗漏拒绝、变量重排、嵌套插值、原文不一致拒绝、英文分支保留和源码范围约束。
- 生成的语言查找表一致性检查通过。
- 对干净的 v0.1.62 源码校验并应用补丁成功；设置索引检查通过（186 个上游条目）。新增语言入口在搜索时单独加入。
- Debug 和 Release 构建成功。
- 公开的 `tools/build.py --base-app … --configuration debug` 从新的上游克隆目录完成构建，并通过签名校验。安装的最终版本为 Release 构建。
- 新应用的独立 bundle ID、中文默认值、上游更新源移除均已核对。
- `codesign --verify --deep --strict` 对中文应用和未修改的原版应用均通过。此检查只验证签名结构完整性，不表示 Apple 公证或 Developer ID 身份认证。

## Releases 安装包

- 提供 Apple 芯片版 `Cra-Chinese-0.1.62-zh.1-macos-arm64.dmg` 和 `SHA256SUMS.txt`；安装和浏览无需 Python、Node.js、Xcode 或预装原版 Cra。
- `hdiutil verify` 与 SHA-256 检查通过；已只读挂载并核对应用版本、arm64 架构和 Applications 链接。
- 挂载后的应用通过签名完整性及上游动态库路径检查，并与已完成启动验证的本机安装版本逐文件一致。打包未重新编译或改动应用。
- 包含 Cra / 本地化 MIT 许可证、Chromium / Sparkle 许可证、资源声明，以及从待发布引擎提取的完整 Chromium 署名页面。
- 当前未使用 Developer ID 签名，也未经 Apple 公证。本机 `spctl --assess --type execute` 返回拒绝；没有声称通过 Gatekeeper。其他 Mac 的首次下载启动也可能被系统拦截，需要使用者自行决定是否允许。

## 行为与回归

- 4 项中文 Swift 测试通过：稳定标识不变、权限来源/类型保留、中文菜单与未知文字回退、中英文设置搜索。
- 英文 CraCore 回归共 3,358 项，3,357 项通过；1 项上游图标渲染测试失败，详见下文。
- 上游 `scripts/test.sh` 共运行 83 组；除上述 CraCore 组外，其他 82 组通过。未禁用失败测试，也未放宽上游断言。
- 已实际操作首次使用引导、主窗口、设置页和语言选择，确认中文能显示；已验证切换 English、重启生效，并恢复简体中文。
- 在已安装的 Release 应用中搜索「标签页高度」，结果能跳转并高亮相应设置。检查中未观察到该页面的中文截断或控件遮挡。
- 已观察到恢复后的网页正常显示；这不是对所有网站或 Chromium 功能的完整兼容性测试。

## 已知验证限制

失败用例：`AppIconGridTests.theTilesAreTheIconsAsMacOSDrawsThem`。其调用的 `scripts/render-icon-as-macos.sh` 在本机无法读取上游 `AppIcon.icon`，返回 `Could not open “AppIcon.icon”.`；同一脚本在未修改的 v0.1.62 源码中也能复现。

上游构建脚本针对旧 Xcode 有图标兼容处理，构建时提示 Xcode 26.6 不能读取该图标中的 macOS 27 特性，产出的图标不包含这些特性。应用本身能够构建和启动。因为这项限制，不能将完整回归描述为「全部通过」。

仍可能存在未触达的漏译或语境问题，特别是底层错误、开发诊断和第三方界面。本记录不替代独立语言审校、跨设备测试、Apple 签名授权或安全审计。
