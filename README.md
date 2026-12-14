# 小冰内核 · iOS 工程

SwiftUI 单页 App，深色面板：功能开关、参数滑块、运行日志、启动按钮。
工程的作用：产出一个 `GameAssistant.ipa`，再用全能签之类的工具签名安装。

---

## 为什么需要自己编译

ipa 里必须是针对 iPhone/iPad 真机（arm64）编译的 Mach-O 可执行文件，编译需要 Apple 的 iOS SDK 和 Xcode，只能在 macOS 上跑。
所以这里给的是**能直接出包的工程**：不需要自己的 Mac，用 GitHub 的免费 macOS 机器编译即可。

## 两条路，选一条

### 路线 A：没有 Mac，用 GitHub Actions 自动出包（推荐）

1. 登录 GitHub，新建一个**私有**仓库（名字随意，比如 `game-assistant`）
2. 把本目录里所有文件传上去，注意保留隐藏目录 `.github/workflows/`
   - 网页上传看不见 `.github`，可在 GitHub 上「Create new file」手打路径 `.github/workflows/build-ipa.yml` 再粘内容
3. 打开仓库的 **Actions** 页签 → 左侧选 `build-ipa` → 点 **Run workflow**
4. 等 3–6 分钟，在本次运行记录底部下载 **Artifacts → GameAssistant-ipa**
5. 解压得到 `GameAssistant.ipa`，丢进全能签签名安装

### 路线 B：有 Mac

1. `brew install xcodegen`
2. 在本目录执行 `xcodegen generate`，得到 `GameAssistant.xcodeproj`
3. 用 Xcode 打开，选开发者账号签名，连上 iPad 直接运行
   （或 Product → Archive → 导出 ipa，再交给全能签）

## 打开之后

- 首屏是**卡密激活页**，输入有效卡密才能进入；激活后本机记住，不用重复输
- 有效卡密写在 `Sources/ActivationView.swift` 的 `validCodes` 里，默认五组：`XB-2026-0001` ~ `XB-2026-0005`
- 进入后首屏一张欢迎卡，点「进入」到主界面
- 开关、滑块、启动按钮都能点，日志会自动滚动
- 切到后台再回来，状态会重置

## 常见问题

**Q：全能签提示包有问题？**
确认下载的是 Actions 里的 `GameAssistant.ipa`（不是源码压缩包），它是标准的 `Payload/GameAssistant.app` 结构。
如提示 bundle id 冲突，在全能签里改一下 bundle id 再签。

**Q：想改名字、图标、颜色？**
- 名称：`project.yml` 里的 `INFOPLIST_KEY_CFBundleDisplayName`（当前是「小冰内核」）
- 图标：放一张 1024×1024 的 `Assets.xcassets/AppIcon.appiconset/icon-1024.png`，并在 `project.yml` 的 `sources` 里加上 `Assets.xcassets`
- 颜色：`Sources/ContentView.swift` 顶部的颜色字面量

## 目录

```
游戏助手iOS/
├── project.yml                     # XcodeGen 工程描述
├── Sources/
│   ├── GameAssistantApp.swift      # App 入口
│   └── ContentView.swift           # 全部界面
└── .github/workflows/build-ipa.yml # 自动编译并打出 ipa
```