# 课间 · RECESS（Flutter 原生客户端 · Phase 1）

基于 **Flutter 3** 重写的原生移动端客户端，沿用 **v104 Claude 温润纸感与编辑部排版审美**，直接复用现有 **WorkBuddy BaaS**（与网页版共用全部账号、资料与 19 张数据表，零迁移）。

## 已完成（Phase 1 MVP）

- **云端客户端 (`lib/core/workbuddy_client.dart`)**：对照 `workbuddy-cloud.js` 封装的纯 Dart REST 客户端，支持 `x-wb-webapp-access-key` + Bearer JWT、`flutter_secure_storage` 持久化、手机号验证码/邮箱密码登录、PostgREST 表查询、签名图 URL、发帖、评论与点赞。
- **Claude 纸感主题 (`lib/core/theme/app_theme.dart`)**：
  - 浅色模式：暖米白纸底 `#FAF9F5` + 纯白卡片 `#FFFFFF` + 暖石细描边 + 暖炭墨 `#141413`
  - 深色模式：暖炭黑 `#1A1918` + 阶梯卡片 `#232220` / `#2C2B28` + 暖米白字 `#ECEAE4`
  - 6 套可切换强调色（默认赤陶 `#D97757`，保留海蓝/紫罗兰/薄荷/琥珀/玫瑰）
  - 展示标题使用衬线体 + 序号/计数使用等宽数字 (`tabularFigures`)
- **核心页面**：
  - **首页**：压缩版编辑部 Hero + 6 张核心功能磁贴（2×3）+ 可展开的「更多校园功能（07–13）」抽屉
  - **论坛**：未登录轻量引导卡、登录后底部发帖弹层（含 `public / members / private` 可见范围）、3 行摘要截断（点击展开）、16:10 图片卡、点赞乐观更新、帖子详情与评论回复 + 全屏双指缩放看图
  - **登录**：手机号验证码 / 邮箱密码双标签登录
  - **设置**：外观（跟随系统 / 浅色 / 深色）、6 色主题色切换、账号信息与退出登录
  - **更新日志**：按日期折叠（默认展开最近 2 天），内置最新 `v104` 记录

## 快速运行

> 本压缩包只包含跨平台核心源码（`lib/`、`pubspec.yaml`），首次在本地请先补齐平台壳目录：

```bash
# 1. 进入目录并生成 android/ ios/ 平台配置（不会覆盖 lib/ 和 pubspec.yaml）
cd recess_flutter
flutter create . --org com.kangking.paperbazaar --project-name recess_flutter

# 2. 安装依赖
flutter pub get

# 3. 真机或模拟器运行
flutter run
```

## 打包发布

```bash
# Android APK / AAB
flutter build apk --release
flutter build appbundle --release

# iOS（需 macOS + Xcode）
flutter build ipa --release
```

## 后续扩展（Phase 2 & 3）

- **Phase 2**：沿用 `WorkBuddyClient.select() / insert()` 模式，依次接入 `tasks`、`confessions`、`teams`、`announcements`、`polls`、`resources`、`direct_messages`、`system_mails`。
- **Phase 3**：接入 AI 搭子 SSE 流式对话、工具箱本地存储、系统推送与分享。
