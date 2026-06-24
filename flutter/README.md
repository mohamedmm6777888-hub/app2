# 南医护考 - Flutter双端学习应用

> 专为南京医科大学护理学院学生设计的一站式学习备考工具
> 基于 Flutter 3.x 框架，支持 Web 网页端 + Android 手机端

## 📱 功能特性

| 模块 | 功能 |
|------|------|
| **📚 考试倒计时** | 添加多场考试，首页动态倒计时卡片，AI自动生成阶段性学习计划 |
| **🤖 AI课前预习** | 上传PPT/课件，AI自动拆分为知识点条目，勾选框标记学习完成，进度条实时显示 |
| **🧠 AI知识点讲解** | 选中知识点可唤起AI生成通俗易懂的讲解 |
| **✍️ 配套自测题** | AI根据知识点自动生成选择题，支持作答、判对错 |
| **📝 题库刷题** | 手动添加/查看全部题目，错题本自动收录，三Tab切换（全部/未做/错题本） |
| **🃏 艾宾浩斯闪卡** | AI自动生成闪卡，按1-2-4-7-15-30天间隔复习，翻转学习 |
| **⏱️ 番茄专注** | 25/5/15分钟专注计时，每日番茄统计，累计专注时长 |
| **📓 云端笔记** | 创建/编辑/置顶笔记，支持关联课程 |
| **☁️ 数据同步** | 导出/导入JSON备份，所有学习进度云端同步 |

## 🛠️ 技术栈

- **框架**: Flutter 3.x (Dart)
- **状态管理**: Provider
- **本地存储**: SharedPreferences (JSON序列化)
- **AI引擎**: DeepSeek API
- **文件处理**: file_picker + archive (PPTX解析)
- **跨平台**: Web + Android (一套代码)

## 📁 项目结构

```
nursing_study_app/
├── pubspec.yaml              # 依赖配置
├── analysis_options.yaml     # Lint配置
├── lib/
│   ├── main.dart             # 入口文件
│   ├── config/
│   │   └── api_config.dart   # DeepSeek API配置
│   ├── models/
│   │   ├── exam.dart         # 考试模型
│   │   ├── course.dart       # 课程模型
│   │   ├── knowledge_point.dart  # 知识点模型
│   │   ├── quiz_question.dart    # 题目模型
│   │   ├── flashcard.dart    # 闪卡模型
│   │   └── note.dart         # 笔记模型
│   ├── services/
│   │   ├── deepseek_service.dart  # DeepSeek API服务
│   │   ├── storage_service.dart   # 本地存储服务
│   │   └── ppt_service.dart      # PPT文件解析
│   ├── providers/
│   │   └── app_state.dart    # 全局状态管理
│   ├── screens/
│   │   ├── home_screen.dart      # 首页仪表盘
│   │   ├── exam_screen.dart      # 考试管理
│   │   ├── ai_preview_screen.dart # AI预习
│   │   ├── quiz_screen.dart      # 刷题
│   │   ├── flashcard_screen.dart # 闪卡
│   │   ├── pomodoro_screen.dart  # 番茄钟
│   │   ├── notes_screen.dart     # 笔记
│   │   └── settings_screen.dart  # 设置
├── web/
│   ├── index.html           # Web入口
│   └── manifest.json        # Web配置
```

## 🚀 在线编译打包教程

### 前提条件

1. **DeepSeek API Key**: 在 [https://platform.deepseek.com](https://platform.deepseek.com) 注册获取
2. **源代码**: 本项目完整代码位于 `nursing_study_app/` 目录

### 方式一：Zapp.run（在线编辑器，推荐快速测试）

[Zapp.run](https://zapp.run) 是一个免费的在线Flutter IDE。

**步骤：**
1. 打开 [https://zapp.run](https://zapp.run)
2. 点击 **"New Project"** → **"From GitHub"**
3. 或者点击 **"Import"** → 直接上传本项目 `nursing_study_app` 文件夹
4. 等待环境加载完成（约1-2分钟）
5. 在右侧预览窗口即可看到Web版运行效果
6. 修改 `lib/config/api_config.dart` 中的API Key配置

**限制**: Zapp.run主要支持Web预览，不支持直接打包APK

---

### 方式二：FlutLab（在线IDE，支持APK打包）

[FlutLab](https://flutlab.io) 是一个功能完整的在线Flutter IDE，支持构建APK。

**步骤：**

1. **注册账号**
   - 打开 [https://flutlab.io](https://flutlab.io)
   - 注册免费账号（支持GitHub登录）

2. **创建项目**
   - 点击 **"Create Project"** → **"Import Project"**
   - 选择 **"Import from ZIP"**
   - 将本项目的 `nursing_study_app` 文件夹打包为ZIP上传
   - 或者选择 **"From Git"**，输入你的GitHub仓库地址

3. **配置API Key**
   - 在FlutLab文件树中找到 `lib/config/api_config.dart`
   - 在 `ApiConfig` 类中将你的DeepSeek API Key填入
   - 或者在App运行时，在"设置"页面输入API Key

4. **运行Web版测试**
   - 点击顶部 **"Run"** 按钮
   - 选择 **"Chrome"** 或 **"Web"** 模式
   - 等待编译完成即可预览

5. **打包Android APK (免费版可用)**
   - 点击顶部菜单 **"Build"** → **"APK"**
   - 选择构建类型：**Debug**（测试用）或 **Release**（分发用）
   - 等待编译完成（约5-15分钟）
   - 编译完成后，点击 **"Download APK"** 下载

6. **打包Android App Bundle (Google Play发布)**
   - 点击 **"Build"** → **"App Bundle"**
   - 下载 `.aab` 文件用于Google Play发布

---

### 方式三：GitHub Actions + Codemagic（专业CI/CD）

[Codemagic](https://codemagic.io) 是专为Flutter设计的CI/CD平台，每月免费500分钟构建时长。

**步骤：**

1. **上传代码到GitHub**
   ```bash
   # 在本地（或直接在GitHub网页上创建仓库）
   git init
   git add .
   git commit -m "Initial commit"
   git remote add origin https://github.com/你的用户名/nursing_study_app.git
   git push -u origin main
   ```

2. **注册Codemagic**
   - 打开 [https://codemagic.io](https://codemagic.io)
   - 使用GitHub账号登录
   - 点击 **"Add application"**
   - 选择刚推送的 `nursing_study_app` 仓库

3. **配置构建**
   - 选择分支：`main`
   - 构建类型：勾选 **Android** 和 **Web**
   - 点击 **"Start new build"**

4. **下载APK**
   - 构建完成后（约10-20分钟）
   - 在 **"Build results"** 页面
   - 点击 **"Download APK"** 下载安装包

---

### 方式四：GitHub Actions 手动配置

在项目根目录创建 `.github/workflows/build.yml`：

```yaml
name: Build Flutter APK

on:
  push:
    branches: [ main ]
  workflow_dispatch:  # 手动触发

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: "3.16.0"
          channel: "stable"
      
      - name: Install dependencies
        run: flutter pub get
      
      - name: Build APK
        run: flutter build apk --release
      
      - name: Build Web
        run: flutter build web
      
      - name: Upload APK
        uses: actions/upload-artifact@v3
        with:
          name: release-apk
          path: build/app/outputs/flutter-apk/*.apk
      
      - name: Upload Web
        uses: actions/upload-artifact@v3
        with:
          name: web-build
          path: build/web
```

**使用方法：**
1. 在GitHub仓库中创建 `.github/workflows/build.yml` 文件
2. 将上述内容粘贴进去
3. 推送代码到 `main` 分支
4. 在GitHub仓库页面点击 **Actions** 标签
5. 选择 **"Build Flutter APK"** 工作流
6. 点击 **"Run workflow"** → **"Run workflow"**
7. 等待构建完成，在 **Summary** 页面下载APK

---

## ⚙️ 配置DeepSeek API

1. 打开App → 底部导航 → 最右边菜单 → **设置**
2. 在"DeepSeek API 配置"区域输入你的API Key
3. 点击 **"保存API Key"**
4. API Key在 [https://platform.deepseek.com/api_keys](https://platform.deepseek.com/api_keys) 获取

> **注意**: DeepSeek API Key是使用AI功能（知识点拆分、生成讲解、自测题、学习计划、闪卡生成）的**必需配置**。如果不配置API Key，除AI外的所有功能（考试倒计时、刷题、闪卡复习、番茄钟、笔记）依然可以正常使用。

## 📦 本地运行（可选，需要安装Flutter）

如果你想在本地开发环境运行：

```bash
# 1. 安装Flutter
# 访问 https://flutter.dev/docs/get-started/install 下载安装

# 2. 验证安装
flutter doctor

# 3. 进入项目目录
cd nursing_study_app

# 4. 安装依赖
flutter pub get

# 5. 运行Web版
flutter run -d chrome

# 6. 运行Android版（连接手机或打开模拟器）
flutter run

# 7. 打包APK
flutter build apk --release

# 8. 打包Web
flutter build web
```