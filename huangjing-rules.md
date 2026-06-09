# 黄精健康 App 开发规范

## 架构分层
- View 层不能直接访问 Supabase，必须通过 Controller → Service
- Controller 不能包含复杂业务逻辑
- 所有健康数据操作统一经过 HealthDataHub

## 命名规范
- 文件/目录：lowercase_with_underscores
- 类：UpperCamelCase
- 方法/变量：lowerCamelCase
- 常量：lowerCamelCase
- 局部变量禁止 _ 前缀
- 导入排序：dart: → package: → 相对路径（字母序）

## 代码风格
- 优先 final 字段
- 不用 new 关键字
- 空构造函数体用 ; 不用 {}
- 用 .isEmpty 不用 .length == 0
- 用 async/await 不用 .then()
- catch 块必须带 on 子句或至少打印日志

## 注释规范
- 公共 API 用 /// 文档注释
- 第一句概括核心功能，以句号结尾
- 在注释中用 [方括号] 引用类型和方法名

## 性能规则
- build() 方法中避免重复创建对象，优先 const
- 用 ListView.builder 代替直接 .map() 生成子元素
- 动画中避免使用 Opacity widget，直接用半透明颜色

## 禁止事项
- 不要在 lib 内部用 package: 导入自己
- 不要用 cast() 改变集合类型
- 不要用 Function 类型，用完整函数签名
- 不要用 FutureOr<T> 作为返回类型

## 目录结构
lib/
├── controllers/   # GetX 控制器
├── services/      # 业务逻辑 + 数据访问
├── views/         # UI 页面
├── core/          # 基础设施
└── theme/         # 主题