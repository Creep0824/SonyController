# 索尼电视遥控器 - iOS

使用 SwiftUI 开发的简洁索尼电视遥控器 iOS App，通过 WiFi 局域网控制你的索尼 Bravia 电视。

## 功能特性

- ✨ 自动发现局域网内的索尼电视（SSDP 协议）
- ✍ 支持手动输入 IP 地址
- 🔋 电源开关控制
- 🔊 音量控制（增加/减少/静音）
- 🎯 方向导航键（上/下/左/右 + 确认）
- 💾 自动保存上次连接的设备
- 🎨 支持深色模式
- 🔄 按键触感反馈

## 环境要求

- iOS 16.0+
- Xcode 15.0+
- Swift 5.9+
- 支持索尼 Bravia 电视（需在电视设置中开启"远程控制"）
- iPhone 和电视必须连接在同一个 WiFi 网络

## 编译运行

1. 在 Xcode 中打开 `SonyRemote/Package.swift`
2. 在项目设置中设置你的开发团队
3. 编译并运行到 iOS 设备

**手动创建 Xcode 项目：**
1. Xcode: 文件 → 新建 → 项目 → iOS → App
2. 名称: `SonyRemote`，界面: `SwiftUI`，语言: `Swift`
3. 使用本仓库中的文件替换生成的文件
4. Info.plist 已经添加了 `NSLocalNetworkUsageDescription` 和 `NSBonjourServices` 配置

## 电视端设置

1. 在索尼电视上打开：**设置 → 网络 → 远程控制 → 开启**
2. 如果自动发现失败，请记下电视的 IP 地址，手动输入
3. 确保手机和电视连接到同一个 WiFi 网络

## 项目架构

- **MVVM** 架构，使用 `@Observable`
- **分层结构：**
  - `App/`: 应用入口和主导航协调器
  - `Core/Network`: IRCC 协议和 API 客户端
  - `Core/DeviceDiscovery`: SSDP 设备发现
  - `Core/Storage`: 本地存储保存已选设备
  - `Features/`: UI 层，按功能模块划分

## 通信协议

使用索尼官方 IRCC over IP 协议：
- SSDP 用于设备发现
- HTTP POST 请求发送到 80 端口 /sony/ircc 端点
- 使用 JSON-RPC 格式传输 IRCC 指令码

## 许可证

MIT
