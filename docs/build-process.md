# 打包过程

## 1. 获取源码

从官方 GitHub 仓库克隆源码并检出 README 中的提交。使用 `git rev-parse HEAD` 记录版本。

## 2. 准备环境

本次机器运行 macOS 15.8.4，架构为 x86_64。独立 Node.js 版本为 24.24.0。上游通过 package.json 指定 pnpm 版本。安装 Xcode Command Line Tools 后运行 `pnpm install --frozen-lockfile`。

## 3. 构建

运行 `pnpm run package:desktop:mac:x64:unsigned`。上游脚本编译 Host、Electron 和 Web，准备 Python、Node 和 pnpm 运行时，安装生产依赖并组装 DMG。

## 4. 本次问题与处理

- 内置 Node 的原生模块签名限制导致 koffi 加载失败。改用独立官方 Node x64 后依赖安装成功。
- GitHub 的 Python 资源下载超时。通过 GitHub Release API 下载同一资源，验证锁文件中的 SHA-256 后放入下载缓存。
- Documents 文件提供器附加 FinderInfo，导致 codesign 失败。清理生成目录的 FinderInfo 后，将 Builder 输出到本机临时目录完成打包。

最后一步在上游构建已完成的情况下，于 apps/desktop 目录运行

```bash
xattr -dr com.apple.FinderInfo .desktop-build/targets/mac-x64
DSH_DESKTOP_APP_ID=com.deepseek.harness \
DSH_DESKTOP_UNSIGNED=1 \
DSH_DESKTOP_TARGET_PLATFORM=darwin \
DSH_DESKTOP_TARGET_ARCH=x64 \
DSH_DESKTOP_BUILD_VERSION=0.3.0-rc.4 \
pnpm exec electron-builder --config electron-builder.config.mjs \
  --mac --x64 --publish never \
  --config.directories.output=/private/tmp/dsh-x64-artifacts
```

## 5. 验证

```bash
hdiutil verify path/to/package.dmg
hdiutil attach path/to/package.dmg -readonly
file '/Volumes/卷名/DeepSeek Harness.app/Contents/MacOS/DeepSeek Harness'
hdiutil detach '/Volumes/卷名'
shasum -a 256 path/to/package.dmg
```

本次 Builder 成功退出，主程序为 x86_64，hdiutil 校验通过。运行时准备阶段的 Host 启动及 Office 文档检查也已通过。未进行 Apple 公证或其他机器上的安装验证。
