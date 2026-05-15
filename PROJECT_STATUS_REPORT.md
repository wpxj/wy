# 黄精健康 App - 项目状态报告

> 生成时间：2026-05-14  
> 项目路径：e:\flutter_application_1\huangjing_health_v2

---

## 一、项目基础信息

| 项目名称 | 黄精健康 (huangjing_health_v2) |
|---------|------------------------------|
| 项目类型 | Flutter 移动应用 |
| Flutter SDK | ^3.11.1 |
| Dart SDK | ^3.11.1 |
| 项目版本 | 1.0.0+1 |
| 状态 | 开发中 |

### 第三方依赖包

| 包名 | 版本 | 用途 |
|------|------|------|
| cupertino_icons | ^1.0.8 | iOS 风格图标 |
| supabase_flutter | ^2.12.2 | Supabase 后端服务 |
| flutter_dotenv | ^5.1.0 | 环境变量管理 |
| shared_preferences | ^2.2.2 | 本地存储 |
| get | ^4.6.6 | 状态管理 |
| fl_chart | ^0.68.0 | 图表绘制 |
| intl | ^0.19.0 | 国际化 |
| geolocator | ^13.0.0 | 地理位置 |
| http | ^1.2.2 | HTTP 请求 |
| permission_handler | ^11.3.1 | 权限管理 |
| local_auth | ^2.3.0 | 生物识别认证 |
| image_picker | ^1.1.2 | 图片选择 |
| m3e_design | ^0.2.1 | Material 3 主题引擎 |
| flutter_animate | ^4.5.0 | 动效库 |
| liquid_glass_ui | ^0.4.0 | 玻璃拟态 UI |

---

## 二、文件结构总览

```
lib/
├── main.dart                          # 应用入口、路由配置
├── core/
│   └── supabase_client.dart           # Supabase 客户端初始化
├── controllers/                       # 全局控制器 (GetX)
│   ├── user_controller.dart          # 用户状态管理
│   ├── health_controller.dart        # 健康数据控制器
│   ├── weight_controller.dart        # 体重数据控制器
│   ├── weather_controller.dart        # 天气数据控制器
│   └── ai_status_controller.dart      # AI 状态控制器
├── models/                            # 数据模型
│   ├── chat_models.dart               # 聊天相关模型
│   ├── health_data.dart               # 健康数据模型
│   └── weight_data.dart               # 体重数据模型
├── services/                          # 业务服务层
│   ├── auth_service.dart              # 认证服务 (登录/注册)
│   ├── invite_service.dart            # 邀请码服务
│   ├── avatar_storage_service.dart    # 头像存储服务
│   ├── biometric_service.dart         # 生物识别服务
│   ├── chat_service.dart              # 聊天服务 (本地)
│   ├── chat_remote_service.dart       # 聊天服务 (远程)
│   ├── deepseek_service.dart          # DeepSeek AI 服务
│   ├── doubao_service.dart            # 豆包 AI 服务
│   ├── health_data_service.dart       # 健康数据服务
│   ├── health_remote_service.dart     # 健康数据远程服务
│   ├── moments_remote_service.dart    # 朋友圈远程服务
│   ├── notification_service.dart      # 推送通知服务
│   ├── open_meteo_service.dart        # Open-Meteo 天气服务
│   ├── settings_service.dart          # 设置服务 (本地)
│   ├── settings_remote_service.dart   # 设置服务 (远程)
│   ├── weather_service.dart           # 天气服务 (和风)
│   ├── weight_data_service.dart       # 体重数据服务
│   ├── weight_remote_service.dart     # 体重数据远程服务
│   └── data_sync_service.dart         # 数据同步服务
├── views/                             # 页面视图
│   ├── auth/
│   │   └── login_page.dart            # 登录/注册页面
│   ├── home/
│   │   ├── home_page.dart             # 首页 (玻璃拟态+动效)
│   │   └── data_page.dart             # 数据统计页面
│   ├── health/
│   │   ├── steps_page.dart            # 步数记录页
│   │   ├── water_page.dart            # 饮水记录页
│   │   ├── sleep_page.dart            # 睡眠分析页
│   │   ├── heart_rate_page.dart       # 心率监测页
│   │   └── weight_page.dart           # 体重记录页
│   ├── chat/
│   │   └── chat_page.dart             # 聊天列表页
│   ├── profile/
│   │   ├── profile_page.dart          # 个人中心页
│   │   ├── profile_detail_page.dart   # 资料详情页
│   │   └── profile_setup_page.dart    # 首次设置向导
│   ├── settings/
│   │   ├── notification_settings_page.dart  # 通知设置页
│   │   └── privacy_settings_page.dart      # 隐私设置页
│   └── weather/
│       └── weather_page.dart          # 天气详情页
├── theme/
│   └── app_theme.dart                 # 主题配置 (M3E Design)
└── widgets/                           # 通用组件
    ├── common_widgets.dart            # 通用组件库
    └── invite_bottom_sheet.dart       # 邀请码底部弹窗
```

---

## 三、核心功能清单及完成状态

### 3.1 用户认证模块 ✅ 完成

| 功能 | 状态 | 说明 |
|------|------|------|
| 邮箱登录 | ✅ | 支持验证 |
| 邮箱注册 | ✅ | 支持邀请码 |
| 生物识别登录 | ✅ | 指纹/面容 ID |
| 邀请码系统 | ✅ | 6位码生成、验证、次数限制、过期机制 |
| 用户资料 | ✅ | profiles 表存储 |
| 头像上传 | ✅ | Supabase Storage |

### 3.2 健康数据模块 ✅ 完成

| 功能 | 状态 | 说明 |
|------|------|------|
| 步数记录 | ✅ | 目标 10000 步 |
| 饮水记录 | ✅ | 目标 8 杯 |
| 睡眠分析 | ✅ | 目标 8 小时 |
| 心率监测 | ✅ | 数值记录 |
| 卡路里 | ✅ | 消耗记录 |
| 体重记录 | ✅ | 含历史图表 |
| BMI 计算 | ✅ | 自动计算 |

### 3.3 天气功能 ✅ 完成

| 功能 | 状态 | 说明 |
|------|------|------|
| Open-Meteo API | ✅ | 免费天气 API |
| 当前位置天气 | ✅ | 经纬度获取 |
| 温度显示 | ✅ | 实时温度 |
| 天气图标 | ✅ | 根据天气代码映射 |
| 穿衣建议 | ✅ | 基于温度区间 |

### 3.4 AI 分析模块 ✅ 完成

| 功能 | 状态 | 说明 |
|------|------|------|
| DeepSeek 对话 | ✅ | deepseek-chat 模型 |
| 豆包对话 | ✅ | 火山引擎 ARK API |
| AI 切换控制 | ✅ | AiStatusController |
| 对话历史存储 | ✅ | ai_conversations 表 |

### 3.5 社交功能 🔄 进行中

| 功能 | 状态 | 说明 |
|------|------|------|
| 聊天列表 | ✅ | UI 完成 |
| 私聊功能 | ✅ | 消息收发 |
| 好友列表 | ✅ | 分组管理 |
| 群聊功能 | ✅ | 群消息 |
| 朋友圈 | ⚠️ | UI 框架，点赞/评论待完善 |

### 3.6 服用打卡 ❌ 未实现 (已清理)

| 功能 | 状态 | 说明 |
|------|------|------|
| 服药记录 | ❌ | 已移除相关代码 |
| 用药提醒 | ❌ | 已移除相关代码 |

---

## 四、Supabase 后端详情

### 4.1 数据表 (public schema)

| 表名 | 行数 | RLS | 用途 |
|------|------|-----|------|
| profiles | 1 | 已启用 | 用户资料 |
| health_metrics | - | 已启用 | 健康指标 |
| daily_health_records | - | 已启用 | 每日健康数据 |
| weight_records | - | 已启用 | 体重记录 |
| health_goals | - | 已启用 | 健康目标 |
| weight_goals | - | 已启用 | 体重目标 |
| friend_groups | - | 已启用 | 好友分组 |
| contacts | - | 已启用 | 联系人/好友 |
| chat_groups | - | 已启用 | 群聊 |
| group_members | - | 已启用 | 群组成员 |
| chat_messages | - | 已启用 | 聊天消息 |
| ai_conversations | - | 已启用 | AI 对话历史 |
| ai_messages | - | 已启用 | AI 消息 |
| moments | - | 已启用 | 朋友圈动态 |
| moment_comments | - | 已启用 | 朋友圈评论 |
| moment_likes | - | 已启用 | 朋友圈点赞 |
| user_settings | - | 已启用 | 用户设置 |
| invite_codes | - | 已启用 | 邀请码记录 |
| user_invites | - | 已启用 | 用户邀请关系 |
| purchases | - | 已启用 | 购买记录 |
| push_logs | - | 已启用 | 推送日志 |
| advice_templates | - | 已启用 | AI 建议模板 |

### 4.2 Storage Buckets

| Bucket | 用途 | 大小限制 |
|--------|------|----------|
| avatars | 用户头像 | 5MB |
| moments | 朋友圈图片 | 10MB |

### 4.3 已删除的表 (cleanup_dose.sql)

- ~~hj_medicines~~ ✅ 已删除
- ~~hj_dose_logs~~ ✅ 已删除
- ~~dose_logs~~ ✅ 已删除

### 4.4 Auth 配置

- 邮件模板：已配置
- Redirect URLs：需配置本地开发域名和正式域名

---

## 五、UI 设计系统详情

### 5.1 主题配置 (app_theme.dart)

| 配置项 | 亮色模式 | 暗色模式 |
|--------|----------|----------|
| 种子色 | #4CAF50 | #4CAF50 |
| 背景色 | 系统默认 | #0D2818 (深墨绿) |
| Surface | 系统默认 | #1A3D2E |
| 卡片圆角 | 20dp | 20dp |
| 按钮圆角 | 20-24dp | 20-24dp |

### 5.2 玻璃拟态分层规范

| 层级 | blur 值 | 使用场景 |
|------|---------|----------|
| 顶层 | 8 | 顶部天气/问候区 |
| 中层 | 6 | 健康数据卡片、功能卡片 |
| 底层 | 5 | 列表/贴士区域 |

**组件**: `LiquidGlassContainer` (liquid_glass_ui 包)

### 5.3 动效规范

| 类型 | 实现 | 参数 |
|------|------|------|
| 入场动画 | fadeIn + slideY | delay: 100ms 递增, duration: 400ms |
| 按钮按压 | scale 弹性回弹 | 1 → 0.95 → 1.05 → 1 |
| 图标浮动 | moveY 循环 | 周期 2s, offset: -10px |
| 曲线 | Curves.easeOutBack | 用于回弹效果 |

**注意**: 禁用 GetX 的 `.ms` / `.seconds` 扩展，统一使用 `const Duration(milliseconds: X)`

### 5.4 暗色模式适配

- 自定义颜色需同时适配亮/暗模式
- 玻璃拟态暗色下 opacity: 0.15~0.2
- 使用 `Theme.of(context).colorScheme` 优先

---

## 六、技能与工具配置

### 6.1 CodeBuddy 技能

| 技能名称 | 路径 | 用途 |
|----------|------|------|
| huangjing-rules | .codebuddy/skills/huangjing-rules/ | 项目开发规范 |
| karpathy-guidelines | .codebuddy/skills/karpathy-guidelines/ | AI 编码指南 |

### 6.2 Specter SDD 规格文档

| 文档 | 路径 | 用途 |
|------|------|------|
| UI 设计系统 | specs/ui-design-system.spec.md | UI 规范规格书 |

### 6.3 清理的规格文档

| 文档 | 状态 |
|------|------|
| specs/dose-checkin.spec.md | ✅ 已删除 |

---

## 七、已知问题与待办事项

### 7.1 已知问题

1. **UI 玻璃拟态效果** - 如未显示，请执行 `flutter pub get` + 热重启
2. **登录页面** - 存在重复的 `@override` 注解 (第 214-215 行)
3. **聊天消息** - 目前为本地存储，远程同步待完善
4. **朋友圈** - 点赞/评论功能需对接后端
5. **邀请码奖励** - 邀请关系记录已实现，奖励机制未实现

### 7.2 待办事项

| 优先级 | 事项 | 说明 |
|--------|------|------|
| 高 | 完善聊天消息远程同步 | chat_remote_service 对接 |
| 中 | 朋友圈完整功能 | 点赞、评论对接后端 |
| 中 | 数据图表优化 | fl_chart 丰富展示 |
| 低 | 数据导出功能 | 用户数据导出 |
| 低 | 深色模式完善 | 测试暗色适配 |
| 低 | 推送通知完善 | notification_service |

### 7.3 建议的下一步开发方向

1. 完善聊天功能的远程同步
2. 实现朋友圈完整功能（点赞、评论）
3. 添加数据导出/备份功能
4. 完善推送通知功能
5. 添加深色模式全面测试

---

## 八、环境配置

### .env 配置

```
SUPABASE_URL=https://fmdhjgnyilcoaifcbabh.supabase.co
SUPABASE_ANON_KEY=已配置
DEEPSEEK_API_KEY=已配置
豆包 API Key=已配置
```

---

*此报告由 CodeBuddy AI 自动生成*
