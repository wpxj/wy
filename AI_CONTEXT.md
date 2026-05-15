# DeepSeek AI 上下文 - 黄精健康 App

> 本文档为 AI 助手提供项目完整上下文，请基于此内容回答关于黄精健康 App 的所有问题。
> 数据库信息由 DeepSeek 确认，最后更新：2026-05-14

---

## 一、项目概述

**项目名称**：黄精健康  
**项目代号**：huangjing_health_v2  
**项目类型**：Flutter 移动应用（Android/iOS）  
**核心理念**：日常化健康管理助手，以黄精草药为灵感，采用暖绿色调

### 技术栈

| 类别 | 技术 | 版本 |
|------|------|------|
| 框架 | Flutter | 3.11.1 |
| 语言 | Dart | 3.11.1 |
| 状态管理 | GetX | ^4.6.6 |
| 后端 | Supabase (PostgreSQL) | ^2.12.2 |
| UI 引擎 | Material 3 (m3e_design) | ^0.2.1 |
| 玻璃拟态 | liquid_glass_ui | ^0.4.0 |
| 动画 | flutter_animate | ^4.5.0 |
| 图表 | fl_chart | ^0.68.0 |
| AI 服务 | DeepSeek / 豆包 | - |
| 天气 API | Open-Meteo | 免费无需 Key |

---

## 二、核心功能完成状态

| 模块 | 功能 | 状态 |
|------|------|------|
| 认证 | 邮箱注册/登录，邀请码，生物识别 | ✅ 完成 |
| 健康数据 | 步数/饮水/睡眠/心率/卡路里/体重 | ✅ 完成 |
| 天气 | Open-Meteo 实时天气 (免费) | ✅ 完成 |
| AI 对话 | DeepSeek + 豆包 双模型 | ✅ 完成 |
| 社交 | 好友/群聊/朋友圈 (UI 完成，部分后端待对接) | 🔄 进行中 |
| 服用打卡 | 已完全移除 | ❌ 未实现 |

---

## 三、项目目录结构

```
lib/
├── main.dart                          # 入口文件，注册全局控制器和路由
├── core/
│   └── supabase_client.dart           # Supabase 客户端初始化
├── controllers/                       # GetX 控制器
│   ├── user_controller.dart          # 用户状态 (displayName, isLoggedIn 等)
│   ├── health_controller.dart        # 健康数据 (步数/饮水/睡眠/心率)
│   ├── weight_controller.dart        # 体重记录和 BMI 计算
│   ├── weather_controller.dart       # 天气数据 (温度/天气状况)
│   └── ai_status_controller.dart     # AI 模型切换状态
├── models/                            # 数据模型
│   ├── chat_models.dart               # ChatMessage, ChatGroup, Contact
│   ├── health_data.dart               # HealthData, DailyHealthRecord
│   └── weight_data.dart              # WeightRecord
├── services/                          # 业务服务层
│   ├── auth_service.dart              # 登录/注册/邮箱验证
│   ├── invite_service.dart            # 邀请码生成与验证
│   ├── avatar_storage_service.dart    # 头像上传至 Supabase Storage
│   ├── biometric_service.dart         # 指纹/面容 ID 认证
│   ├── chat_service.dart              # 聊天本地存储
│   ├── chat_remote_service.dart       # 聊天远程同步
│   ├── deepseek_service.dart          # DeepSeek API 调用
│   ├── doubao_service.dart            # 豆包/火山引擎 API 调用
│   ├── health_data_service.dart       # 健康数据 CRUD
│   ├── open_meteo_service.dart        # Open-Meteo 天气 API
│   ├── weather_service.dart           # 和风天气 API
│   ├── weight_data_service.dart       # 体重数据 CRUD
│   ├── settings_service.dart          # 用户设置本地存储
│   └── notification_service.dart      # 推送通知
├── views/                             # 页面
│   ├── auth/login_page.dart           # 登录/注册页
│   ├── home/home_page.dart            # 首页 (含玻璃拟态)
│   ├── home/data_page.dart            # 数据统计页
│   ├── health/steps_page.dart         # 步数记录
│   ├── health/water_page.dart          # 饮水记录
│   ├── health/sleep_page.dart         # 睡眠分析
│   ├── health/heart_rate_page.dart    # 心率监测
│   ├── health/weight_page.dart        # 体重记录
│   ├── chat/chat_page.dart            # 聊天列表
│   ├── profile/profile_page.dart      # 个人中心
│   ├── profile/profile_detail_page.dart  # 资料编辑
│   ├── profile/profile_setup_page.dart   # 首次设置向导
│   ├── settings/notification_settings_page.dart  # 通知设置
│   ├── settings/privacy_settings_page.dart      # 隐私设置
│   └── weather/weather_page.dart      # 天气详情
├── theme/
│   └── app_theme.dart                 # Material 3 主题配置
└── widgets/                           # 通用组件
    └── invite_bottom_sheet.dart       # 邀请码弹窗
```

---

## 四、数据库表结构 (Supabase - public schema)

### 4.1 数据表清单 (21 张)

| 表名 | 用途 | RLS |
|------|------|-----|
| profiles | 用户扩展资料 (昵称/头像/性别/年龄/身高/体重等) | ✅ |
| user_settings | 用户偏好设置 (通知/暗色模式/隐私等) | ✅ |
| user_invites | 用户邀请关系 | ✅ |
| invite_codes | 邀请码 (6位，次数限制，过期) | ✅ |
| health_metrics | 单次健康指标 (心情/精力/睡眠) | ✅ |
| daily_health_records | 每日健康汇总 (步数/饮水/睡眠/心率/卡路里) | ✅ |
| health_goals | 健康目标 | ✅ |
| weight_records | 体重记录 | ✅ |
| weight_goals | 体重目标 | ✅ |
| contacts | 好友/联系人 | ✅ |
| friend_groups | 好友分组 | ✅ |
| chat_messages | 聊天消息 | ✅ |
| chat_groups | 群聊 | ✅ |
| group_members | 群成员 | ✅ |
| moments | 朋友圈动态 | ✅ |
| moment_comments | 朋友圈评论 | ✅ |
| moment_likes | 朋友圈点赞 | ✅ |
| ai_conversations | AI 对话会话 | ✅ |
| ai_messages | AI 消息 | ✅ |
| advice_templates | AI 建议模板 | ✅ |
| push_logs | 推送日志 | ✅ |
| purchases | 购买记录 | ✅ |

### 4.2 表字段详情

**profiles** - 用户资料表
```
- id (uuid, PK)
- uid (text)                     # 友好 UID
- nickname (text)                # 昵称
- age (integer)                  # 年龄
- gender (text)                  # 性别
- height (real)                 # 身高 cm
- weight (real)                 # 体重 kg
- phone (text)                  # 电话
- avatar (text)                 # 头像 URL
- is_profile_completed (boolean) # 是否完成设置向导
- created_at (timestamptz)
```

**user_invites** - 用户邀请关系
```
- id (uuid, PK)
- user_id (uuid, FK → auth.users)
- invite_code (text)
- created_at (timestamptz)
```

**invite_codes** - 邀请码表
```
- id (uuid, PK)
- code (text, unique)            # 6位邀请码
- creator_id (uuid, FK → auth.users)
- max_uses (integer)           # 最大使用次数
- uses_count (integer)          # 已使用次数
- expires_at (timestamptz)     # 过期时间
- created_at (timestamptz)
```

**health_metrics** - 健康指标
```
- id (uuid, PK)
- user_id (uuid, FK → auth.users)
- date (date)
- steps (integer)
- steps_goal (integer)
- water (integer)
- water_goal (integer)
- sleep_hours (real)
- sleep_goal (real)
- calories (integer)
- heart_rate (integer)
- created_at (timestamptz)
- updated_at (timestamptz)
```

**daily_health_records** - 每日健康汇总
```
- id (uuid, PK)
- user_id (uuid, FK → auth.users)
- date (date)
- mood (integer)               # 心情 1-5
- energy (integer)             # 精力 1-5
- notes (text)
- created_at (timestamptz)
```

**weight_records** - 体重记录
```
- id (uuid, PK)
- user_id (uuid, FK → auth.users)
- weight (real)                # 体重 kg
- bmi (real)                   # BMI 值
- recorded_at (timestamptz)
```

**user_settings** - 用户设置 (18 个字段)
```
- id (uuid, PK)
- user_id (uuid, FK → auth.users)
- notification_enabled (boolean)
- reminder_time (time)
- biometric_enabled (boolean)
- dark_mode (text)            # system/light/dark
- ai_model (text)             # deepseek/doubao
- ... (其他设置字段)
```

**contacts** - 好友/联系人
```
- id (uuid, PK)
- user_id (uuid, FK → auth.users)
- friend_id (uuid, FK → auth.users)
- group_id (uuid, FK → friend_groups)
- status (text)               # pending/accepted/blocked
- created_at (timestamptz)
```

**friend_groups** - 好友分组
```
- id (uuid, PK)
- user_id (uuid, FK → auth.users)
- name (text)
- sort_order (integer)
- created_at (timestamptz)
```

**chat_groups** - 群聊
```
- id (uuid, PK)
- name (text)
- avatar (text)
- creator_id (uuid)
- created_at (timestamptz)
```

**group_members** - 群成员
```
- id (uuid, PK)
- group_id (uuid, FK → chat_groups)
- user_id (uuid, FK → auth.users)
- role (text)                 # admin/member
- joined_at (timestamptz)
```

**chat_messages** - 聊天消息
```
- id (uuid, PK)
- sender_id (uuid, FK → auth.users)
- receiver_id (uuid, FK → auth.users)
- group_id (uuid, FK → chat_groups)
- content (text)
- type (text)                 # text/image/system
- is_read (boolean)
- created_at (timestamptz)
```

**ai_conversations** - AI 对话会话
```
- id (uuid, PK)
- user_id (uuid, FK → auth.users)
- model (text)                # deepseek/doubao
- title (text)
- created_at (timestamptz)
- updated_at (timestamptz)
```

**ai_messages** - AI 消息
```
- id (uuid, PK)
- conversation_id (uuid, FK → ai_conversations)
- role (text)                 # user/assistant
- content (text)
- created_at (timestamptz)
```

**moments** - 朋友圈动态
```
- id (uuid, PK)
- user_id (uuid, FK → auth.users)
- content (text)
- images (text[])             # 图片 URL 数组
- location (text)
- likes_count (integer)       # 点赞数
- comments_count (integer)    # 评论数
- created_at (timestamptz)
```

**moment_comments** - 评论
```
- id (uuid, PK)
- moment_id (uuid, FK → moments)
- user_id (uuid, FK → auth.users)
- content (text)
- created_at (timestamptz)
```

**moment_likes** - 点赞
```
- id (uuid, PK)
- moment_id (uuid, FK → moments)
- user_id (uuid, FK → auth.users)
- created_at (timestamptz)
```

---

## 五、数据库函数

| 函数名 | 用途 |
|--------|------|
| `generate_unique_invite_code()` | 生成唯一邀请码 |
| `handle_new_user()` | 注册时自动创建 profiles 记录 |
| `increment_likes()` | 朋友圈点赞数 +1 |
| `decrement_likes()` | 朋友圈点赞数 -1 |
| `increment_comments()` | 朋友圈评论数 +1 |
| `decrement_comments()` | 朋友圈评论数 -1 |
| `update_updated_at_column()` | 自动更新 updated_at 字段 |

---

## 六、触发器

| 触发器 | 触发条件 | 执行的函数 |
|--------|----------|-----------|
| `on_auth_user_created` | 新用户注册时 | `handle_new_user()` |
| 所有含 `updated_at` 的表 | `BEFORE UPDATE` | `update_updated_at_column()` |
| `moments` 点赞相关 | `AFTER INSERT/DELETE` | `increment_likes()` / `decrement_likes()` |
| `moments` 评论相关 | `AFTER INSERT/DELETE` | `increment_comments()` / `decrement_comments()` |

---

## 七、RLS 策略

所有用户数据表均启用 RLS，规则统一：
- **用户规则**：`auth.uid() = user_id` 或等价逻辑
- **邀请码表**：额外提供公开读取有效码策略
- **朋友圈表**：可读取公开动态，可管理自己的动态

---

## 八、Storage Buckets

| Bucket | 公开 | 大小限制 | 用途 |
|--------|------|----------|------|
| avatars | Public | 5MB | 用户头像 |
| moments | Public | 10MB | 朋友圈图片 |

---

## 九、API 配置

| 服务 | 地址 | 认证 |
|------|------|------|
| Supabase | `https://fmdhjgnyilcoaifcbabh.supabase.co` | anon key |
| DeepSeek | `https://api.deepseek.com/v1` | API Key |
| 豆包 | `https://ark.cn-beijing.volces.com/api/v3` | API Key + Endpoint ID |
| Open-Meteo | `https://api.open-meteo.com/v1/forecast` | 无需 Key |

---

## 十、UI 设计系统 (huangjing-rules)

### 10.1 主题配置

| 配置项 | 值 |
|--------|-----|
| 种子色 | `#4CAF50` (暖绿) |
| 暗色背景 | `#0D2818` (深墨绿) |
| 亮色背景 | `#F5F7FA` |
| 引擎 | `m3e_design` (Material 3 Expressive) |
| 卡片圆角 | 20dp |
| 按钮圆角 | 24dp |
| 弹窗圆角 | 24dp |

### 10.2 玻璃拟态分层

使用 `LiquidGlassContainer` 组件：

| 层级 | blur | opacity | 使用场景 |
|------|------|---------|----------|
| 顶层 | 8 | 0.15 | 顶部天气/问候区 |
| 中层 | 6 | 0.12-0.25 | 健康数据卡片 |
| 底层 | 5 | 0.20 | 列表/贴士 |

### 10.3 动效规范

- 包：`flutter_animate`
- **禁止使用** GetX 的 `.ms` / `.seconds`，统一用 `const Duration()`
- 入场：`fadeInUp`，间隔 100ms，曲线 `easeOut`
- 按钮：`scale` 弹性回弹，曲线 `easeOutBack`
- 图标：`moveY` 循环浮动，周期 2s

### 10.4 暗色模式

- 所有自定义颜色需同时适配亮/暗
- 玻璃拟态暗色下 opacity 降至 0.15~0.2

---

## 十一、CodeBuddy 技能

| 技能 | 位置 | 用途 |
|------|------|------|
| huangjing-rules | `.codebuddy/skills/huangjing-rules/` | 项目开发规范 |
| karpathy-guidelines | `.codebuddy/skills/karpathy-guidelines/` | AI 编码指南 |
| UI 设计规范 | `specs/ui-design-system.spec.md` | UI 设计规范 |

---

## 十二、已删除/未实现功能

### 12.1 已删除
- ~~hj_medicines 表~~ - 药物管理表
- ~~hj_dose_logs 表~~ - 服药记录表
- ~~dose_logs 表~~ - 备用服药记录
- ~~specs/dose-checkin.spec.md~~ - 相关需求文档

### 12.2 待实现
- 朋友圈点赞/评论后端对接
- 聊天消息远程同步
- 数据导出功能
- 天气详情页适配 Open-Meteo

---

## 十三、问答参考

**Q: 这个项目用什么技术栈？**  
A: Flutter + GetX + Supabase + Material 3，包含玻璃拟态 UI 和 AI 对话功能。

**Q: 如何添加新的健康数据字段？**  
A: 在 `health_metrics` 表添加字段 → 在 `HealthController` 添加 observable → 在 `home_page.dart` 添加 UI 展示。

**Q: 邀请码是怎么生成的？**  
A: `generate_unique_invite_code()` 函数生成唯一邀请码。

**Q: 天气数据从哪里来？**  
A: Open-Meteo 免费 API，无需 API Key，通过经纬度获取。

**Q: AI 对话支持哪些模型？**  
A: DeepSeek (deepseek-chat) 和豆包 (火山引擎 ARK)，可通过 `AiStatusController` 切换。

**Q: 朋友圈点赞数是如何更新的？**  
A: 通过数据库触发器 `increment_likes()` / `decrement_likes()` 自动更新 `moments.likes_count`。

---

*此文档为 AI 上下文文件，请基于此内容回答所有项目相关问题。*
