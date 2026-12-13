# 源食者

一个基于 SwiftUI 的家庭菜谱与点餐 iOS MVP，最低支持 iOS 17。

## 已实现

- 创建家庭组，自动生成 6 位数字家庭码
- 通过家庭码邀请、校验并在本地加入新成员
- 切换当前家庭成员身份
- 新建、编辑、删除菜谱
- 菜谱可自由存为草稿；发布前必须至少填写一个做法步骤
- 从相册选择菜谱照片
- 记录食材、用量、做法步骤、用时、份量和难度
- 菜谱搜索、分类筛选、草稿筛选和收藏
- 做菜视频广场：发现、家庭、我的三个内容入口
- 视频支持公开、仅家庭可见、仅自己可见三种权限
- 从相册发布做菜视频，并可关联家庭菜谱
- 按日期和早餐/午餐/晚餐分别点餐
- 从家庭菜谱选择，或自由填写想吃的菜
- 为做饭的人留言，例如少辣、汤汁多一点
- 家庭成员点餐汇总和今日心愿单
- 本地 JSON 持久化
- 视频文件保存在应用本地目录，权限过滤在数据层统一执行
- 首次启动示例家庭，便于直接体验

## 打开方式

1. 在 macOS 上打开 `源食者.xcodeproj`。
2. 选择任意 iPhone 模拟器。
3. 点击 Run。

真机运行时，请在 Xcode 的 Signing & Capabilities 中选择自己的 Team，并按需修改 Bundle Identifier。

## 编译并安装到 iPhone

Xcode 云端环境配置与工具链说明见 `XCODE_ENVIRONMENT.md`。

### 方案 A：有 Mac

1. 用 Xcode 打开 `源食者.xcodeproj`。
2. 在 Target 的 Signing & Capabilities 中选择自己的 Apple 开发团队。
3. 将 Bundle Identifier 改成自己账号下唯一的标识。
4. 用数据线连接 iPhone，在 Xcode 顶部选择该设备。
5. 点击 Run。首次安装后，还需要在 iPhone 的“设置 > 通用 > VPN 与设备管理”中信任开发者证书。

免费 Apple ID 也可以在 Xcode 中完成个人签名，但应用通常每 7 天需要重新签名。

### 方案 B：只有 Windows

工程已包含 `.github/workflows/build-unsigned-ipa.yml`：

1. 安装 GitHub Desktop 并登录 GitHub。
2. 在 GitHub Desktop 中选择 `File > Add local repository`，目录选择本工程的 `源食者` 文件夹。
3. 填写提交说明并点击 `Commit to main`。
4. 点击 `Publish repository`，选择公开仓库，然后发布。
5. 打开仓库的 Actions 页面，等待或手动运行 `Build unsigned iOS IPA`。
6. 构建成功后，下载 `源食者-unsigned-ipa` 工作流产物。
7. 在 Windows 安装 iTunes、iCloud 和 Sideloadly 的桌面版。不要使用 Microsoft Store 版本。
8. 用数据线连接 iPhone，解锁手机并选择“信任此电脑”。
9. 在 iPhone 的“设置 > 隐私与安全性 > 开发者模式”中开启开发者模式，然后重启手机。
10. 在 Sideloadly 中选择 iPhone 和 `源食者-unsigned.ipa`，在电脑本地输入自己的免费 Apple ID 完成安装。
11. 首次启动被拦截时，进入“设置 > 通用 > VPN 与设备管理”，信任对应的开发者证书。

也可以不使用 GitHub Desktop，改为在命令行把工程推送到 GitHub：

```powershell
Set-Location "$env:TEMP\源食者"
git config user.name "你的 GitHub 用户名"
git config user.email "你的 GitHub 登录邮箱"
git add .
git commit -m "Initial Source Eater iOS app"
git branch -M main
git remote add origin https://github.com/你的用户名/source-eater.git
git push -u origin main
```

推送后，`.github/workflows/build-unsigned-ipa.yml` 会自动在 macOS 构建机中编译工程并上传 IPA。

不要在聊天、代码或仓库中提交 Apple ID 密码、双因素验证码或开发者证书。免费 Apple ID 签名的应用通常每 7 天需要重新安装或续签；付费 Apple Developer Program 可使用 TestFlight 或有效期更长的分发方式。

也可以在装有 Xcode 的 Mac 上直接运行：

```bash
chmod +x scripts/build-unsigned-ipa.sh
./scripts/build-unsigned-ipa.sh
```

脚本会生成 `build/源食者-unsigned.ipa`。

## 数据与同步说明

当前版本是无需后端即可运行的本地 MVP。家庭码、邀请页、加入校验、多成员数据模型和视频三级权限已经完成，但所有数据与视频文件都保存在当前设备。因此“公开”目前表示公开给本机 App 内可见的成员；“仅家庭”按当前家庭成员过滤；“仅自己”只允许作者本人查看。

真正跨设备邀请需要二选一：

- 使用 CloudKit 或 Firebase 建立家庭码查询与实时同步
- 使用 CloudKit Sharing，把共享链接或家庭记录分享给 iCloud 用户

数据读写集中在 `FamilyStore`，后续可以在不改动主要界面的情况下替换为云端仓库。

## 目录

```text
源食者/
  Models/FamilyModels.swift     # 家庭、成员、菜谱、点餐模型
  Data/FamilyStore.swift        # 状态操作与本地持久化
  Theme/AppTheme.swift          # 暖色视觉系统
  Components/                   # 通用组件
  Views/                        # 欢迎、今日、菜谱、点餐、视频广场、家庭页面
```
