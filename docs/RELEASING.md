# 发布预编译安装包

普通使用者下载 Releases 中的 DMG 即可。下面的步骤仅用于维护者发布版本，不是安装要求。

## 准备

1. 按 README 构建 Release 应用，完成相应测试。
2. 确认应用中没有用户数据、私密凭据或未授权的发布密钥。
3. 更新随包安装说明、第三方许可和源代码版本。`packaging/licenses/Chromium.txt` 来自 Chromium 159.0.8154.74 的 LICENSE；`Sparkle.txt` 来自 Sparkle 2.10.0 的 LICENSE。升级引擎或依赖时必须同步更新。
4. 使用下面的开发辅助工具从**待发布应用本身**提取完整 Chromium 署名页面。它需要 Node.js；最终用户不需要任何开发工具。

```bash
mkdir -p .work
node tools/extract-credits.mjs '/path/to/Cra 中文版.app' .work/Chromium-Credits.html
bash tools/package-dmg.sh '/path/to/Cra 中文版.app' dist .work/Chromium-Credits.html
```

打包脚本使用 macOS 自带工具，将已构建的应用、Applications 链接、中文安装说明和许可文件放入 DMG，不改动应用内容和签名。输出包含 DMG 以及 `SHA256SUMS.txt`；文件已经存在时拒绝覆盖。

## 发布前验证

验证 DMG 完整性，挂载后再次检查应用签名、版本和架构，并逐文件核对应用与构建产物一致。需要完成安装/启动检查；若与本机已经完成启动验证的安装版本逐文件一致，可以复用该项验证，但不能据此声称已在其他 Mac 或隔离下载环境中通过 Gatekeeper。不要将 `codesign --verify` 成功描述成 Apple 公证成功。

当前环境没有 Developer ID 签名证书。0.1.62-zh.2 因此以未公证的社区预览版发布，Release 页面明确标识此状态，不声称能在所有 Mac 上免提示启动。以后使用自己的证书、公证凭据和所需权限构建时，应按上游的签名顺序处理嵌套组件，并单独验证 Gatekeeper。

Release 必须关联相应源码提交，附上 DMG、SHA256SUMS.txt 和测试/功能限制。上传后核对 GitHub 返回的附件摘要和本地 SHA-256；不发布用户浏览器资料目录。
