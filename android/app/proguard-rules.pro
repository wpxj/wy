# Flutter 基础混淆规则
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Supabase 相关规则
-keep class io.supabase.** { *; }
-dontwarn io.supabase.**

# GetX 相关规则
-keep class com.get.** { *; }

# 忽略 Google Play Core 动态交付（App 未使用此功能）
-dontwarn com.google.android.play.core.**
-keep class com.google.android.play.core.** { *; }

# 通用保留规则
-keepattributes Signature
-keepattributes *Annotation*
-keepattributes EnclosingMethod
-keepattributes InnerClasses
