# CatPet

一只会在 macOS 桌面上乱跑、被点击会吐槽你的贱萌小猫桌宠。

CatPet 是一个早期实验性的 macOS 桌面宠物应用。它会悬浮在桌面上，可以被拖动，会随机走动，偶尔扑跳，点击它还会弹出欠揍又可爱的吐槽气泡。

> 当前版本：**v0.1.0** 内测版  
> 平台：macOS arm64（Apple Silicon）  
> 状态：早期原型，功能仍在快速变化中  
> 完整变更历史请查看 [CHANGELOG.md](CHANGELOG.md)

---

## Preview

![App Icon](docs/images/app-icon.png)

> 截图预览待补充。欢迎提交 PR 添加实际运行截图！

---

## Features

当前已实现：

- 透明桌面猫猫窗口
- 无边框悬浮显示
- 可拖拽移动
- 点击猫猫触发吐槽气泡
- 随机走动
- Run + Fall 组合出的随机扑跳动作（20%触发概率）
- 像素猫素材帧动画
- 优化后的高可读性对话气泡
- 自定义 App 图标
- 基础屏幕边界限制，避免猫猫跑丢

---

## Download

正式下载包请查看 [GitHub Releases](https://github.com/your-username/CatPet/releases)。

建议下载：

```txt
CatPet-v0.1.0-mac-arm64.dmg
```

如果没有 Release 包，也可以从源码构建（见下文）。

---

## Run

下载后双击 `CatPet.app` 即可运行。

### macOS 安全提示

当前内测版暂未进行 Apple Developer ID 签名和 notarization，首次打开时 macOS 会提示“无法验证开发者”。

**临时解决方式（任选其一）：**

1. 右键点击 `CatPet.app` → 选择“打开” → 在弹出的对话框中再次选择“打开”
2. 或：系统设置 → 隐私与安全性 → 允许打开 CatPet

---

## Build from Source

### 系统要求

- macOS（Apple Silicon / arm64）
- Xcode Command Line Tools（或 Xcode.app）

```bash
# 安装 Command Line Tools（如果没有）
xcode-select --install

# 克隆仓库
git clone https://github.com/your-username/CatPet.git
cd CatPet

# 编译并打包
./build.sh

# 运行
open CatPet.app
```

> 编译完成后，所有产物在 `CatPet.app/` 目录下。无需 Xcode，无需 CocoaPods，无需 SPM 依赖。

---

## Project Structure

```txt
CatPet/
├── Sources/CatPet/                  # 源码
│   ├── CatPetApp.swift              # 入口 + 窗口配置
│   ├── CatViewModel.swift           # 状态机、动作、定时器
│   ├── ContentView.swift            # 顶层视图 + 手势
│   ├── CatCharacterView.swift       # 帧动画渲染
│   └── SpeechBubbleView.swift       # 对话气泡样式
├── Resources/                       # 运行时资源（帧图片）
├── FreeCatCharacterAnimations/      # 原始 sprite sheet
├── tools/
│   └── png2icns.swift               # PNG → .icns 转换工具
├── docs/images/                     # 文档素材
├── build.sh                         # 一键构建脚本
├── Package.swift                    # Swift Package 定义
├── Info.plist                       # 应用元信息
├── README.md
├── CHANGELOG.md
├── LICENSES.md
└── .gitignore
```

---

## Known Issues

当前版本仍然有一些限制：

- 还没有真正的睡觉动画，睡觉状态目前使用现有素材临时表现
- 说话动作目前主要依赖气泡，猫本身没有专门的 talking 动画
- 点击/生气动作仍然复用现有素材
- 暂未接入 AI 聊天
- 暂未提供设置面板
- 暂未进行正式签名与 notarization
- 当前优先支持 macOS arm64（Apple Silicon）
- Intel Mac 需要手动调整构建参数

---

## Roadmap

计划中的功能：

- [ ] 更完整的猫猫动作素材（sleep / angry / talking 动画）
- [ ] 设置面板（说话频率、动作开关等）
- [ ] 更多吐槽台词 & 用户自定义台词
- [ ] AI 聊天模式
- [ ] 勿扰模式（会议时不跳出来）
- [ ] 开机启动选项
- [ ] 多平台支持探索（Intel Mac）

---

## Assets and Credits

CatPet 使用了第三方猫猫 sprite 素材以及自定义设计的 App 图标。

所有素材的详细授权说明请查看 [LICENSES.md](LICENSES.md)。

**发布前请再次确认所有素材授权合规性。**

---

## Disclaimer

CatPet 是一个早期桌宠实验项目，仅供学习、娱乐和内测使用。

- 当前版本 **没有** 收集用户数据
- 当前版本 **没有** 联网 AI 功能
- 后续如果加入 AI 聊天或联网能力，应补充隐私说明

使用本软件所引发的任何问题，作者不承担法律责任。
