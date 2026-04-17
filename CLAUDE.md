# CLAUDE.md

# SonyRemote - CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 项目目标
控制索尼电视的 iOS 遥控器 App，通过 WiFi 局域网控制。

## 项目结构
```
SonyRemote/
├── App/                      # 应用入口
│   ├── SonyRemoteApp.swift   # 主入口
│   └── MainCoordinatorView.swift # 主导航协调器
├── Core/
│   ├── Network/              # 网络通信
│   │   ├── SonyAPIClient.swift    # IRCC API客户端
│   │   └── SonyCommand.swift      # 命令定义
│   ├── DeviceDiscovery/      # 设备发现
│   │   ├── DeviceScanner.swift    # SSDP扫描器
│   │   └── SonyDevice.swift       # 设备模型
│   └── Storage/              # 本地存储
│       └── SavedDeviceStore.swift # 已选设备存储
└── Features/                 # 功能模块
    ├── RemoteControl/        # 遥控器主界面
    ├── DeviceSelection/      # 设备选择
    └── Settings/             # 设置
```

## 技术约定
- 语言：Swift 5.9+，SwiftUI
- 架构：MVVM，ViewModel 用 `@Observable`
- 协议：SSDP 发现设备，IRCC-IP 发送指令
- 最低系统：iOS 16
- 异步：async/await，不用 Completion Handler
- 错误处理：必须用 `Result` 或 `throws`
- 文件命名：PascalCase

## 常用命令

- **Build**: Open `SonyRemote/Package.swift` in Xcode, build and run
- **Requirements**: iOS 16.0+, Xcode 15+

## 当前功能

✓ 已实现基础功能：
- SSDP 自动发现索尼电视
- 手动输入 IP 地址
- 电源开关
- 音量控制（增减 + 静音）
- 方向键（上下左右 + 确认）
- 保存上次连接设备
- 深色模式支持
- 触感反馈
