# OpenClaw Menu Bar Dashboard

macOS 菜单栏应用，用于查看 OpenClaw 本地部署的配置信息。

## 功能特性

- 📋 **配置看板** - 查看用户、身份、记忆、定时任务、Gateway、通信渠道、模型配置
- 🛠️ **技能库** - 点击查看全部技能，支持浏览器中搜索和筛选
- 🎨 **科技风 UI** - 深色主题，霓虹点缀色
- 🔄 **实时刷新** - 支持手动刷新配置

## 安装步骤

### 前置要求

- macOS 12.0+
- Xcode 15.0+
- Python 3 (用于生成技能 HTML 页面)

### 1. 克隆项目

```bash
git clone https://github.com/你的用户名/OpenClawMenuBar.git
cd OpenClawMenuBar
```

### 2. 生成 Xcode 项目

```bash
brew install xcodegen
xcodegen generate
```

### 3. 构建并运行

```bash
# 在 Xcode 中打开
open OpenClawMenuBar.xcodeproj

# 或者使用命令行构建
xcodebuild -project OpenClawMenuBar.xcodeproj -scheme OpenClawMenuBar -configuration Debug build
```

### 4. 运行应用

构建成功后，在 DerivedData 中找到应用并运行：

```bash
open ~/Library/Developer/Xcode/DerivedData/OpenClawMenuBar-*/Build/Products/Debug/OpenClawMenuBar.app
```

应用会在菜单栏显示图标，点击即可查看配置看板。

### 5. 生成技能 HTML（可选）

首次点击「在浏览器中查看全部」时，应用会自动运行 Python 脚本生成技能页面。也可以手动运行：

```bash
python3 generate_skills_html.py
```

## 项目结构

```
OpenClawMenuBar/
├── project.yml                    # XcodeGen 配置
├── generate_skills_html.py       # 技能 HTML 生成脚本
├── OpenClawMenuBar/
│   ├── OpenClawMenuBarApp.swift  # App 入口
│   ├── AppDelegate.swift         # 菜单栏控制器
│   ├── ConfigReader.swift        # 配置读取器
│   ├── Models/
│   │   └── ConfigModels.swift   # 数据模型
│   ├── Views/
│   │   └── ConfigPopoverView.swift  # 看板视图
│   └── Resources/
│       ├── Info.plist
│       ├── OpenClawMenuBar.entitlements
│       └── Assets.xcassets/
└── OpenClawMenuBar.xcodeproj/
```

## 配置数据来源

应用读取 `~/.openclaw/` 目录下的配置文件：

- `workspace/USER.md` - 用户信息
- `workspace/IDENTITY.md` - AI 身份信息
- `workspace/memory/` - 记忆文件
- `cron/jobs.json` - 定时任务
- `openclaw.json` - Gateway、渠道、模型配置
- `workspace/skills/` - 技能列表

## 注意事项

- 应用使用 `LSUIElement` 模式，不会显示在 Dock 中
- 如需完全退出：按住 Option 键点击菜单栏图标，选择「退出」
- Token 等敏感信息仅显示前缀预览

## License

MIT
