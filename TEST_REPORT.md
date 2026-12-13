# 源食者测试报告

## 2026-12-10 更新

本轮完成了视觉系统、菜谱草稿与强制做法校验、做菜视频三级可见性改造。

已通过 Windows 环境静态检查：

- 14 个 Swift 文件均可被 Xcode 工程引用，新增 `VideoSquareView.swift` 已加入 target
- Xcode 工程对象标识全部可解析
- Swift 文件花括号与圆括号平衡
- Git 提交与 whitespace 检查通过
- 源码归档包含新增视频页面与完整项目文件

本轮新增 4 个核心单元测试，当前测试总数为 14，覆盖以下行为：

- 发布菜谱必须至少包含一个做法步骤
- 菜谱草稿允许暂不填写做法
- 公开、家庭、自己三种视频可见范围按当前成员过滤
- 视频二进制文件写入本地目录
- 旧版 JSON 缺少视频字段时仍可加载

本轮未执行真实 Swift/Xcode 编译。当前执行环境的网络被系统代理拦截，无法推送 GitHub 或连接 macOS CI。不能将静态检查结果表述为编译、模拟器或真机测试通过。

测试日期：2026-12-07

## 当前结论

已完成 Windows 环境可执行的结构检查、项目引用检查和代码静态审查，并修复了三个已确认的缺陷。

当前机器没有 macOS、Xcode、iOS Simulator 或可访问的 macOS CI 凭据，因此不能在本机完成以下真实运行测试：

- Swift 编译
- iOS Simulator 安装与启动
- iPhone 真机安装
- Apple ID 签名

任何声称本机已经完成真机测试的结论都不真实。相关自动化测试已经写入工程，但需要把工程推送到 GitHub 后才能执行。

## 已执行的静态测试

- Xcode target 的 14 个 Swift 文件引用与磁盘文件一一对应
- Xcode 工程对象标识和文件引用均可解析
- Xcode 工程花括号结构平衡
- 3 个 Asset Catalog JSON 文件解析通过
- Xcode shared scheme XML 按 UTF-8 解析通过
- 14 个 Swift 文件的花括号和圆括号结构平衡
- 未发现 `try!`、强制类型转换、`fatalError`、TODO 或 FIXME
- 未发现旧项目名 `JiaWei`、旧 Bundle ID 或旧应用名残留
- Git whitespace 检查通过

## 发现并修复的缺陷

### 1. 晚间点餐落到错误餐次

问题：19:00 以后从菜谱详情点击“想吃这道菜”时，日期会落到明天，但餐次仍可能是晚餐。

修复：19:00 以后统一设置为明天早餐，其他时间选择当天下一个餐次。

### 2. 数据保存失败没有用户提示

问题：JSON 写盘失败时只打印控制台日志，界面仍表现为保存成功，用户可能丢失新增数据。

修复：保存失败时记录错误状态，由根界面弹出“数据保存失败”提示。

### 3. 损坏的本地数据会被静默清空

问题：本地 JSON 损坏时，应用会直接回到空状态，没有备份也没有提示。

修复：保留一份 `family.corrupt-<UUID>.json` 备份，并提示用户本地数据无法读取。

## 已准备但尚未执行的自动化测试

### 核心单元测试

`Tests/SourceEaterCoreTests/FamilyStoreTests.swift` 包含 14 个测试：

- 创建家庭、家庭码格式与持久化
- 添加成员、切换身份与持久化
- 多成员为同一餐次点餐
- 修改点餐不产生重复记录
- 删除菜谱后保留已有点餐菜名
- 仅删除当前成员的目标餐次
- 晚间点餐目标切换为次日早餐
- 清空家庭数据
- 保存失败状态提示
- 损坏数据备份与提示
- 发布菜谱步骤强制校验与草稿保存
- 视频三级可见范围过滤
- 视频文件本地保存
- 旧版无视频字段数据兼容

执行命令：

```bash
swift test
```

### iOS Simulator 冒烟测试

`scripts/simulator-smoke-test.sh` 会：

1. 选择一个可用 iPhone Simulator
2. 编译 Debug 模拟器 App
3. 安装 App
4. 启动 App
5. 保存启动截图

### Release 包检查

GitHub Actions 会检查：

- Bundle Display Name 必须为“源食者”
- Bundle Identifier 必须为 `com.yuanshizhe.familyrecipes`
- 主程序必须包含 arm64
- `Assets.car` 必须存在
- Info.plist 必须通过 `plutil` 校验
- IPA 必须通过 `unzip -t` 完整性检查

## 下一步

把工程推送到 GitHub，运行 `Build unsigned iOS IPA`。测试和构建结果会直接显示在 Actions 页面；如果失败，根据失败步骤修复后重新运行。
