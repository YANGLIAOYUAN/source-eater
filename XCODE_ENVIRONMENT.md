# 源食者 Xcode 环境

## 为什么不能直接装在当前电脑

当前电脑是 MSI x86_64 Windows 主机，不是 Apple 硬件。Xcode 官方只支持 macOS。使用非 Apple 硬件运行 macOS 会涉及 Apple 软件许可和硬件兼容性限制，因此工程不采用本机黑苹果方案。

## 已经配置的云端 Xcode 环境

`.github/workflows/build-unsigned-ipa.yml` 使用 GitHub Actions 提供的 `macos-15` 构建机。该环境包含：

- Xcode 和 iOS SDK
- Swift 编译器
- iPhone Simulator
- `xcodebuild`
- `plutil`、`lipo`、`ditto`、`zip` 等打包工具

每次运行会依次执行：

1. 输出并保存 Xcode、Swift、iOS SDK 和 Simulator 版本。
2. 运行 `swift test` 的 9 个核心单元测试。
3. 编译模拟器 App。
4. 把 App 安装到 iPhone Simulator。
5. 启动 App 并保存截图。
6. 编译 Release arm64 App。
7. 校验应用名称、Bundle ID、图标和 Info.plist。
8. 生成未签名 `源食者-unsigned.ipa`。
9. 校验 IPA 压缩包完整性并输出 SHA-256。

## 使用方式

工程必须位于 GitHub 仓库中。每次推送到 `main` 会自动运行，也可以在 Actions 页面手动运行 `Build unsigned iOS IPA`。

构建产物：

- `source-eater-xcode-environment`：Xcode 和 Simulator 环境报告
- `source-eater-simulator-smoke-test`：App 在模拟器启动后的截图
- `源食者-unsigned-ipa`：用于 Sideloadly 本地签名的未签名 IPA

## 签名边界

云端构建机只生成未签名 IPA。免费 Apple ID 的签名必须在安装时由你本人在 Sideloadly 中输入并完成双因素验证。工程不会存储 Apple ID、密码、验证码、证书或描述文件。
