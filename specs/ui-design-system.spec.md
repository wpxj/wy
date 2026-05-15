# UI 设计系统规格书
- 版本: 1.0
- 最后更新: 2026-05-14
- 适用范围: 黄精健康 App 所有页面

## 全局主题
- 种子色: #4CAF50 (暖绿)
- 暗色背景: #0D2818 (深墨绿)
- 主题引擎: m3e_design (Material 3 Expressive)
- 圆角: 卡片20dp, 按钮24dp
- 亮/暗双模式跟随系统

## 玻璃拟态分层
- 顶部天气/问候区: blur=8
- 健康数据/功能卡片: blur=6
- 列表/贴士区域: blur=5
- 组件: LiquidGlassContainer (liquid_glass_ui 包)

## 动效规范
- 入场: fadeInUp, 间隔100ms, 曲线 easeOut
- 按钮按压: scale 弹性回弹, 曲线 easeOutBack
- 图标浮动: moveY 循环, 周期2s
- 实现: flutter_animate 包, 禁用 GetX 时间扩展, 统一用 const Duration

## 色彩语义
- 主色调: Color(0xFF4CAF50)
- 背景浅: #F5F7FA
- 背景暗: #0D2818
- 优先使用 Theme.of(context).colorScheme

## 暗色模式适配
- 所有自定义颜色需同时适配亮/暗
- 玻璃拟态暗色下 opacity 降至 0.15~0.2