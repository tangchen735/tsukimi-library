# 月见书斋 · Tsukimi Library

一个**完全离线**的 Flutter Android 本地小说书架雏形。  
低饱和淡紫 + 奶白、圆角卡片、柔和阴影、毛玻璃与缓慢呼吸感动效，像深夜营业的轻小说文库。

> 只读取用户通过系统文件选择器亲手选择的 TXT；不联网、不扫描存储、不上传任何内容。  
> 阅读进度、书签、封面、短剧路径、书籍信息全部保存在本机。

---

## 1. 已实现功能

| 模块 | 内容 |
| --- | --- |
| 书架首页 | 双列/多列网格、最近阅读继续卡、搜索、最近阅读排序、收藏置顶、空书架引导 |
| 3D 书脊 | `model_viewer_plus` + 本地原创 GLB `assets/models/book_spine.glb`，点击书卡右上角的 3D 按钮打开可拖拽书脊 |
| 书籍详情 | 概览、阅读进度、封面预览/更换/移除、MP4 绑定/播放/解绑、书签预览、文件信息、重命名、删除 |
| TXT 阅读 | 章节目录解析、左右翻章、滚动阅读、字号/行距/纸张设置、自动记录章节与页内进度 |
| 书签 | 收藏当前页、书签列表、点击跳转、删除；存入 Isar |
| 本地短剧 | `video_player` 直接播放本地 MP4/WebM，自定义播放条、倍速、快进/快退、全屏、自动隐藏控件 |
| 存储 | 选中的 TXT/图片/视频复制到应用私有目录；删除书架条目不会删除用户原文件 |
| 编码 | UTF-8、UTF-16 LE/BE、GB18030/GBK（Android 端 JVM 解码；中文 TXT 友好） |
| 动画 | `flutter_animate` 入场、缓慢极光背景、软按压反馈、页面淡入上浮转场 |
| 隐私 | 不声明 `INTERNET`，并用 Manifest Merger 主动移除插件带入的网络权限 |

---

## 2. 页面预览结构

```text
月见书斋
├── 书架首页
│   ├── 品牌 / 搜索 / 3D / 关于
│   ├── 继续阅读（毛玻璃）
│   ├── 我的书架（网格书卡）
│   └── 导入 TXT（悬浮胶囊）
├── 书籍详情
│   ├── 封面 + 标题 + 作者 + 字数/章节
│   ├── 阅读进度 / 从头读 / 继续读
│   ├── 封面 · 本地短剧
│   ├── 书签预览
│   └── 文件信息 / 重命名 / 删除
├── TXT 阅读
│   ├── 左滑右滑翻章
│   ├── 章节内滚动 + 自动进度
│   ├── 书签面板
│   └── 字号 / 行距 / 米白·雾紫·夜读
└── 本地视频
    ├── 点按显隐控件
    ├── 播放/暂停、±10 秒、拖动进度
    ├── 0.75×–2× 倍速
    └── 横屏全屏
```

---

## 3. 环境要求

| 工具 | 版本 |
| --- | --- |
| Flutter | **3.24.0 及以上**（建议 3.27+ stable） |
| Dart | >= 3.5.0 |
| JDK | 17 |
| Android Gradle Plugin | 8.7.3 |
| Gradle | 8.10.2 |
| compileSdk / targetSdk | 35 |
| minSdk | 23 |
| Android 设备 | Android 6.0+，建议 Android 10+ |

关键依赖固定为：

```yaml
file_picker: ^8.1.7
isar: 3.1.0+1
isar_flutter_libs: 3.1.0+1
video_player: ^2.9.2
flutter_animate: ^4.5.2
glassmorphism: ^4.0.0
model_viewer_plus: ^1.9.3
```

> `glassmorphism 3.x` 的 SDK 上限是 Dart 2，不能用于现代 Flutter；本项目使用支持 Dart 3 的 4.0.0。

---

## 4. 运行

### 4.0 没有 Flutter 环境？用 GitHub Actions 一键出 APK

仓库已附带 [`.github/workflows/build-apk.yml`](.github/workflows/build-apk.yml)。你不需要在本地安装 Flutter，只要把项目放进 GitHub 仓库：

1. 注册 / 登录 [GitHub](https://github.com/)；
2. 安装 [GitHub Desktop](https://desktop.github.com/)（本机没有 git 也能用）；
3. GitHub Desktop → **Add existing repository** → 选择 `D:\3D_Novel`；
4. 点 **Publish repository**，建议勾选 **Keep this code private**；
5. 打开这个仓库的网页 → **Actions** → **Build Android APK** → **Run workflow**：
   - `build_mode` 选 `debug`（默认，最稳）
   - 再点绿色 **Run workflow**；
6. 第一次约 5–15 分钟（要下载 Flutter、Gradle、Android SDK）。构建完成后进入该次运行，页面底部 **Artifacts** 下载：
   `tsukimi-library-debug-apk.zip`；
7. 解压得到 `app-debug.apk`，发到手机安装。首次安装需允许“安装未知应用”。

说明：

- 只有你点 **Run workflow** 才会构建；不会自动上传本地文件。
- 这是 **debug 签名 APK**，可直接安装测试，但不能上架 Google Play。
- 选 `release` 也能构建，但当前项目使用 debug 签名，只是体积更小。
- GitHub 私有仓库每月有免费 Actions 分钟数；公开仓库通常免费。构建完成后 Artifact 保留 14 天。

构建日志里如果出现错误，优先看 **Build APK** 这一步的末尾 50 行。

#### 已经安装 git？用命令行上传

先在 GitHub 网页新建一个**空仓库**（不要勾选 Add README / .gitignore / license），复制仓库地址，然后：

```powershell
cd D:\3D_Novel

# 第一次使用 git 时设置身份（把邮箱换成你的 GitHub 邮箱）
git config --global user.name "你的名字"
git config --global user.email "你的邮箱@example.com"

git init -b main
git add .
git commit -m "feat: Tsukimi Library offline novel shelf"
git remote add origin https://github.com/你的用户名/你的仓库名.git
git push -u origin main
```

推送时如果弹出 GitHub 登录窗口，按提示在浏览器授权即可。  
如果命令行要求输入密码，GitHub 现在需要使用 **Personal Access Token**，不是账号密码；在 GitHub 的 Settings → Developer settings → Personal access tokens 生成，权限勾选 `repo` 即可。**不要把 token 发给任何人。**

检查一下哪些文件会被提交：

```powershell
git status --short
```

应该能看到 `lib/`、`android/`、`assets/`、`.github/` 等源码文件，不应该出现 `build/`、`release/`、`.dart_tool/`。确认后再 `git push`。

### 4.1 本地运行

在项目根目录：

```bash
flutter doctor
flutter pub get
flutter run
```

如果使用本仓库自带的 PowerShell 引导脚本：

```powershell
.\tool\bootstrap.ps1          # 只检查依赖
.\tool\bootstrap.ps1 -Run     # pub get 后直接 flutter run
```

如果 `android/gradlew.bat` 或 `android/gradle/wrapper/gradle-wrapper.jar` 因传输方式丢失：

```bash
flutter create --platforms=android --project-name tsukimi_library .
```

该命令只补齐 Android 平台壳，不会删除 `lib/`、`assets/` 与 `pubspec.yaml`。  
本项目**不需要** `build_runner`：`lib/data/models/novel.dart` 末尾已经附带了与 `isar 3.1.0+1` 完全匹配的手写 Schema，避免第一次运行卡在代码生成。

构建 APK：

```bash
flutter build apk --debug
# 或
flutter build apk --release
```

Release 版本当前使用 debug 签名（`android/app/build.gradle` 中 `signingConfig = signingConfigs.debug`），发布前请替换为自己的 keystore。

---

## 5. 第一次使用

1. 安装 APK，打开「月见书斋」。
2. 点「选择一本 TXT」；系统文件选择器里选中你拷入手机的 `.txt`。
   - 应用只处理你选中的文件，不会扫描文件夹或相册。
3. 书会出现在书架上，点卡片进入详情。
4. 详情页可绑定封面（JPG/PNG/WebP）与本地短剧（MP4/WebM/MKV/MOV）。
5. 点「开始阅读」；左右滑动切换章节，上下滚动阅读。
6. 在阅读页点右上角书签按钮收藏当前页。
7. 点书卡右上角 3D 图标查看立体书脊。

### 用示例文件测试

```bash
adb push sample/月见书斋示例.txt /sdcard/Download/
```

然后在应用里「导入一本 TXT」→ 打开「下载」→ 选择该文件即可。

---

## 6. Android 权限与“不联网”说明

### 6.1 文件读取

TXT / 封面 / MP4 都通过 **Storage Access Framework（SAF）** 由用户主动选择：

- `FilePicker.pickFiles(...)` → 系统 Documents UI；
- 返回的临时路径被立即复制到 `path_provider` 提供的应用私有目录
  （`.../tsukimi/files/...`，随应用卸载一起清除）；
- 不申请 `MANAGE_EXTERNAL_STORAGE`；
- 不遍历目录、不扫描相册、不读取未选择的文件；
- 删除书架条目只删除私有副本，不会动用户的原文件。

`AndroidManifest.xml` 中保留的存储权限是给部分旧设备上的文件选择器**兼容回退**用的；应用自身不主动请求、也不会后台读取媒体库。若你准备上架应用商店，可以按目标渠道政策进一步删除未使用的兼容声明。

### 6.2 无网络

`AndroidManifest.xml`：

```xml
<uses-permission
    android:name="android.permission.INTERNET"
    tools:node="remove" />
```

即使 `model_viewer_plus` / `webview_flutter` 等插件的 Manifest 声明了网络权限，最终 APK 的合并 Manifest 也会移除它。  
代码中没有 HTTP 客户端、没有在线字体、没有在线封面。3D 模型来自本地 `assets/models/book_spine.glb`。

构建后可检查合并结果：

```powershell
.\android\gradlew.bat :app:processDebugManifest
Select-String -Path .\build\app\intermediates\merged_manifests\debug\AndroidManifest.xml `
  -Pattern "INTERNET|usesCleartextTraffic"
```

（不同 AGP 版本的 merged manifest 输出目录可能略有差异，可在 `build/app/intermediates` 下搜索 `AndroidManifest.xml`。）

---

## 7. 目录结构

```text
3D_Novel/
├── android/
│   ├── app/src/main/AndroidManifest.xml      # 权限、离线声明
│   ├── app/src/main/kotlin/.../MainActivity.kt # GB18030 解码桥
│   ├── app/build.gradle
│   ├── build.gradle                          # 修复 isar 旧插件 namespace
│   └── gradle/wrapper/                       # 完整 Gradle Wrapper
├── assets/models/book_spine.glb              # 原创程序化 3D 书脊
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── core/
│   │   ├── theme/                            # 奶白/淡紫配色与主题
│   │   ├── utils/                            # 转场、格式化
│   │   └── widgets/                          # 毛玻璃、封面、按压、极光背景
│   ├── data/
│   │   ├── models/novel.dart                 # Isar 模型 + 手写 Schema
│   │   ├── models/bookmark.dart
│   │   ├── repositories/novel_repository.dart
│   │   ├── services/
│   │   │   ├── app_storage.dart              # 私有文件复制/清理
│   │   │   ├── import_service.dart           # 仅选择，不扫描
│   │   │   ├── text_codec_service.dart       # UTF-8/UTF-16/GB18030
│   │   │   └── chapter_parser.dart
│   │   ├── database.dart
│   │   └── library_controller.dart
│   └── features/
│       ├── bookshelf/                        # 首页 + 书卡 + 3D 书脊
│       ├── detail/                           # 详情
│       ├── reader/                           # 阅读、设置、书签
│       └── video/                            # 本地视频
├── sample/月见书斋示例.txt
├── test/
├── pubspec.yaml
└── README.md
```

---

## 8. 数据设计

### 8.1 Isar 集合 `Novel`

一条记录包含：书名、作者、文件名、私有 TXT 路径、封面路径、视频路径、编码、字数、章节数、当前章节、章节内滚动比例、总进度、最近阅读时间、导入时间、书签 JSON、当前章节标题、收藏标记。

Isar 3.1 的原生库由 `isar_flutter_libs` 提供；Android 构建脚本里为旧插件自动补齐了 AGP 8 要求的 `namespace`：

```groovy
plugins.withId("com.android.library") {
    def androidExt = project.extensions.findByName("android")
    if (androidExt != null && androidExt.namespace == null) {
        androidExt.namespace = project.group.toString()
    }
}
```

### 8.2 进度与恢复

- 每个章节独立保存滚动比例（`scrollFraction`），总进度按“章节字符偏移 + 章节内比例”估算。
- 滚动停止约 850 ms 后自动写库；App 进入后台、退出阅读页时也会保存。
- 重新打开时按 `progressChapter` + `progressFraction` 恢复。
- 书签保存章节、章节内比例、章节标题、摘句与时间；点击书签会强制重建目标章节视图并跳到对应位置。

### 8.3 章节解析

默认匹配：

- `第一章 ...`、`第 12 回 ...`、`第三卷 ...`、`第四节 ...`、`第五部 ...`、`第六篇 ...`
- `Chapter 12 ...`

没有章节标题时，整本书作为「正文」一章。规则集中在
`lib/data/services/chapter_parser.dart` 的 `_headingPattern`，可按自己的书源调整。

---

## 9. 自定义视觉

| 文件 | 用途 |
| --- | --- |
| `lib/core/theme/app_colors.dart` | 奶白、淡紫、鼠尾草、茶玫瑰等全部色板 |
| `lib/core/theme/app_theme.dart` | 字体、按钮、圆角、阴影、SnackBar、底部弹层 |
| `lib/core/widgets/ambient_background.dart` | 缓慢极光与纸尘背景 |
| `lib/core/widgets/glass_panel.dart` | 全局毛玻璃容器 |
| `lib/core/widgets/novel_cover.dart` | 默认封面与封面文件渲染 |
| `lib/features/bookshelf/widgets/novel_spine_sheet.dart` | 3D 书脊面板参数 |
| `assets/models/book_spine.glb` | 可替换成你自己的 GLB/glTF 书脊 |

默认封面会按书籍 ID 自动分配低饱和色板，未绑定封面也不会出现空白灰块。

---

## 10. 测试

```bash
flutter test
```

现有测试覆盖：

- 中文章节标题拆分；
- 无章节标题时的单章回退；
- 总进度范围；
- 书签 JSON 编解码与损坏数据兜底。

---

## 11. 已知限制 / 后续可做

1. **Isar 3.1 已停止维护**。普通 4 KB 页大小的 Android 设备可正常使用；部分 Android 15+ 16 KB 页设备可能遇到原生库兼容问题。若要长期维护/上架，建议迁移到社区维护的 `isar_community` 或 Drift。
2. 阅读时会把整本 TXT 读入内存；数 MB 的轻小说没问题，超大合集（几十 MB）首次打开会稍慢。
3. 当前按章节左右滑动、章节内滚动的原型交互；还没有做“双栏仿真翻页 / 全文搜索 / 批注导出”。
4. 书签使用 JSON 存在单条 Isar 记录中，适合原型规模；书签特别多时可拆成独立集合。
5. 3D 书脊依赖 Android System WebView。极少数精简系统若 WebView 不可用，3D 面板可能空白；阅读、书架、视频不受影响。
6. Release 构建目前沿用 debug 签名，发布前请更换 keystore。

---

## 12. 依赖与许可

本项目为原创实现，没有复用他人阅读器项目的源码。  
依赖包遵循各自 pub.dev 许可证；`assets/models/book_spine.glb` 由本项目脚本程序化生成，可自由替换。

如果这个雏形让你想起某个安静的夜晚，就把它改成你自己的书架吧。晚安。
