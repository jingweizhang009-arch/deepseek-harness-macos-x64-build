# DeepSeek Harness Intel macOS 打包记录

记录从 DeepSeek Harness 官方源码生成 Intel x64 DMG 的过程，包含构建命令、环境问题和验证结果。

## 项目来源

上游项目为 [deepseek-ai/deepseek-harness](https://github.com/deepseek-ai/deepseek-harness)。本仓库提供打包记录和辅助脚本，应用源码及其许可见上游。

- 上游提交 `9e7a0955611d0ce6ad198b8b750cbb90ee1d120b`
- 应用版本 `0.3.0-rc.4`
- 目标 macOS x64
- 打包方式本地临时签名，未经 Apple 公证

## 构建

在 macOS 上安装 Git、Xcode Command Line Tools、符合上游要求的 Node.js 和 pnpm。具体过程见 [打包记录](docs/build-process.md)。

```bash
git clone https://github.com/deepseek-ai/deepseek-harness.git
cd deepseek-harness
git checkout 9e7a0955611d0ce6ad198b8b750cbb90ee1d120b
corepack enable
pnpm install --frozen-lockfile
pnpm run package:desktop:mac:x64:unsigned
```

输出位于 `apps/desktop/.desktop-build/targets/mac-x64/unsigned-artifacts/`。

## 本次结果

主程序经 `file` 检查为 Mach-O 64-bit executable x86_64。镜像通过 `hdiutil verify`。

DMG 文件名 `deepseek-harness-0.3.0-rc.4-mac-x64-unsigned.dmg`

SHA-256 `ab03c827a826a64e588c8d79bcfadd9c6c263f98195fde9bf368b256bc6fa535`

## 使用

打开 DMG，将应用拖入 Applications。首次启动时 macOS 可能提示来源未公证。请根据自己的安全策略决定是否打开。应用需要自行配置模型服务凭据。
