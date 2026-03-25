# 编码规范

## 命名规范

| 类型 | 风格 | 示例 |
|------|------|------|
| 函数、方法、变量 | `snake_case` | `get_user`, `is_valid` |
| 类型、结构体、枚举 | `PascalCase` | `UserService`, `AuthError` |
| 常量、静态变量 | `SCREAMING_SNAKE_CASE` | `MAX_RETRIES`, `DEFAULT_TIMEOUT` |
| 生命周期参数 | 短小名称 | `'a`, `'b` |
| 类型参数 | 大写单字母 | `T`, `K`, `V` |

## 错误处理

- 使用 `Result<T, E>` 和 `Option<T>` 表达可能失败的操作
- 禁止在非测试代码中使用 `unwrap()` 或 `expect()`
- 自定义 Error 类型实现 `std::error::Error` trait
- 使用 `thiserror` crate 简化 Error 定义
- 错误消息使用中文，描述清晰

## 代码组织

- 每个模块一个文件（或 `mod.rs` + 子文件）
- 公开 API 必须有 `/// ` 文档注释
- 内部实现细节使用模块内部可见性
- `use` 语句按标准库、外部 crate、内部模块分组

## 提交消息规范

遵循 Conventional Commits：

```
<type>(<scope>): <description>

<body>
```

- `feat`: 新功能
- `fix`: 问题修复
- `docs`: 文档更新
- `refactor`: 重构
- `test`: 测试相关
- `chore`: 构建/工具/依赖更新
