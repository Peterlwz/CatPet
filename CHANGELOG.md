# Changelog

All notable changes to CatPet will be documented in this file.

---

## v0.1.0 (2026-06-24)

### Features

- **透明桌面窗口** — 无边框、置顶、透明背景，猫猫悬浮在桌面上
- **猫猫角色** — 使用像素风 sprite 帧动画，支持 idle / walking / sleeping / talking / dragging / pouncing 状态
- **鼠标拖拽** — 按住猫可拖动位置，松手后停留在当前屏幕位置
- **点击吐槽** — 点击猫猫随机弹出毒舌台词气泡，4 秒自动消失
- **随机走动** — 猫在闲置 5~15 秒后随机走向屏幕内任意位置
- **扑跳动作** — 闲置时有 20% 概率触发 run + fall 组合的扑跳动画，增加活泼感
- **闲置睡猫** — 3 分钟无操作后猫自动睡觉
- **屏幕边界限制** — 猫在任何状态下都不会移出屏幕可见区域
- **自定义 App 图标** — 使用猫猫 logo 作为 .icns 应用图标

### Visual

- 像素素材帧动画，`.interpolation(.none)` 防模糊
- 暖白底色 + 卡其色边框对话气泡，深浅桌面均清晰可读
- 猫面向方向随移动方向翻转

### Technical

- 纯 Swift 构建，依赖仅 macOS SDK
- `build.sh` 一键编译 + 打包 .app
- 内置 `png2icns` 工具从 PNG 源图生成 .icns

### Known

- 睡觉动画暂无专用素材，使用 fall 帧占位
- 暂无正式 Apple Developer ID 签名
- 暂无设置面板
- 暂无 AI 聊天功能
