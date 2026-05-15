---
name: "huangjing-rules"
description: "黄精健康App项目的开发规范，包括数据库、API、状态管理和UI设计约定"
triggers:
  - "黄精健康"
  - "hj_"
  - "健康数据"
  - "Supabase"
  - "RLS策略"
  - "GetX"
  - "Open-Meteo"
---

# 黄精健康项目专属规范

## 命名与目录
- Flutter 项目在 `lib/` 下按功能分层：`views/`, `controllers/`, `services/`, `models/`
- 对于任何涉及数据模型和服务的新功能，确保先实现模型和服务层，然后再编写控制器和视图
- 数据库表用 `hj_` 前缀，如 `hj_health_metrics`, `hj_dose_logs`
- ID 统一使用 UUID 格式（`uuid_generate_v4()`）

## 后端 (Supabase)
- 所有数据操作必须遵循 RLS 策略，普通用户只能读写自己的数据
- 新增表后必须同步添加 RLS 策略，禁止忘记
- 触发器函数命名：`handle_<事件>_<表名>`，如 `handle_new_user_profiles`
- 邀请码机制：生成时保证唯一（递归重试），使用次数有限制，有过期时间

## API 调用
- Open-Meteo 天气服务：`OpenMeteoService.getCurrentWeather(lat, lon)`
- AI 分析服务：豆包 (`DoubaoService`) 和 DeepSeek (`DeepseekService`)，API Key 在 settings 中配置
- 数据统一返回格式：`{success: bool, data: Map?, error: String?}`

## Flutter 状态管理
- 使用 GetX：controllers 存放业务逻辑和 observable 变量
- 页面 UI 应尽可能纯净，数据请求写在 `initState` 或 controller 的 `onInit` 中
- 所有网络请求必须有 try-catch 和错误处理，并给用户提示

## 设计风格
- 主色调：暖绿色 (`#4CAF50` → `#8BC34A`)，符合黄精草药调性
- 卡片：白色背景，16px 圆角，轻阴影
- 字体大小：标题 18px，正文 14px，辅助文字 12px
- 间距标准：标准内边距 16px，组件间隔 10-12px

## 安全与隐私
- `.env` 文件不要提交到 Git，含 API Key
- 用户密码重置链接只允许本地开发域名和正式部署域名
- 每次修改数据库结构后，必须检查 RLS 策略是否依然有效

## AI 助手行为准则
- 在生成任何代码、SQL 或回答项目相关问题时，必须严格遵守上述所有规范。
- 如果规范与提问者要求冲突，应优先指出并建议遵循规范。
- 对新功能，先设计方案，确认表结构、RLS 策略和 API 接口，再生成代码。

## UI 设计系统 (Material 3 Expressive + 液态玻璃 + 动效)

### 全局主题
- 使用 `AppTheme.lightExpressiveTheme` / `AppTheme.darkExpressiveTheme` (来自 `lib/theme/app_theme.dart`)
- 种子色: `#4CAF50` (暖绿)，暗色背景: `#0D2818` (深墨绿)
- 所有组件默认启用 Material 3 大圆角 (卡片20dp, 按钮24dp)

### 玻璃拟态卡片
- 使用 `LiquidGlassContainer` (来自 `liquid_glass_ui` 包)
- 重要信息区域按模糊度分层:
  - 顶部天气/问候: blur=8
  - 健康数据卡片: blur=6
  - 列表/贴士: blur=5
- 保留组件原有的暖绿色调和数据逻辑

### 动效规范
- 使用 `flutter_animate` 包，禁用 GetX 的 `.ms`/`.seconds` 扩展以避免冲突，统一使用 `const Duration(milliseconds: ...)` / `const Duration(seconds: ...)`
- 页面入场: 子元素依次 `fadeInUp`，间隔 100ms，曲线 `Curves.easeOut`
- 按钮/可点击组件: 点击时 `scale` (先缩小再回弹)，曲线 `Curves.easeOutBack`
- 图标/装饰元素: 缓慢循环浮动 `moveY`，周期 2s，`repeat(reverse: true)`

### 色彩语义
- 主色调: `Colors.green[600]` 或 `Color(0xFF4CAF50)`
- 强调色: `Colors.orange`, `Colors.red`, `Colors.blue` 等，用于图标区分
- 背景: 浅色模式 `#F5F7FA`，暗色模式 `#0D2818`
- 所有自定义颜色优先使用 `Theme.of(context).colorScheme` 中的语义色

### 暗色模式适配
- 所有自定义背景、文字、阴影必须同时适配亮色和暗色模式
- 使用 `Theme.of(context).brightness` 判断当前主题，或通过 `ThemeData` 的 `colorScheme` 自动切换
- 玻璃拟态组件在暗色模式下透明度适当降低 (opacity: 0.15~0.2)