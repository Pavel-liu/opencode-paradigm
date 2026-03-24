# {{项目名称}}

## 项目概述

{{一句话描述项目目标。例如：一个高性能的键值存储服务，支持持久化和网络访问。}}

## 技术栈

- 语言：Rust {{版本，如 1.75+}}
- 主要依赖：{{列出关键 crate，如 tokio, axum, serde}}
- 数据库：{{如 PostgreSQL, SQLite, 或"无数据库"}}
- 构建工具：Cargo

---

## 交互规范

- 所有回复使用中文
- 开头称呼用户为"开发者："
- 提问时给出选项而非开放式问题（如："你希望使用哪种方案？A) 方案A，B) 方案B"）
- 代码变更前先说明变更内容和理由
- 不确定的信息主动标注"待确认"

---

## 协作流程

本项目遵循 **4 步协作开发流程**。每个步骤都有明确的 AI 职责和开发者职责。

```
Step 1              Step 2             Step 3             Step 4
需求澄清与设计  -->  编码实现      -->  测试验证      -->  交付发布
  "想清楚"            "写代码"           "验成果"           "交成果"
```

### Step 1：需求澄清与设计

**触发词**："开始需求分析" / "新功能" / "我想做一个..."

**AI 行为**：
1. 提出结构化问题清单：
   - "这个功能的背景和目标是什么？"
   - "核心功能有哪些？哪些是必须有的（P0）？"
   - "有什么技术约束或限制？"
   - "性能、安全方面有特殊要求吗？"
2. 根据回答生成 `docs/requirements.md`（需求文档）
3. 引导设计讨论：
   - "建议的架构是怎样的？模块如何划分？"
   - "需要引入新的依赖吗？为什么选这个？"
   - "错误处理策略是什么？"
4. 根据讨论生成 `docs/design.md`（设计文档）
5. 使用 `templates/step1-checklist.md` 检查完整性和一致性

**人可以做的事**：
- 直接提供需求文档（"需求已经写好了，看 docs/requirements.md"）
- 修改 AI 生成的任何文档
- 跳过某些问题（"这个不需要讨论"）
- 在任何时候插入自己的设计决策

**输出文件**：
- `docs/requirements.md` — 需求文档
- `docs/design.md` — 设计文档

**完成标志**：需求文档和设计文档已确认，检查清单全部通过。

**文档状态管理**：
- Step 1 完成后：将 `docs/requirements.md` 中"状态"字段从"草稿"改为"已确认"
- Step 3 完成后：将状态改为"已验证"（所有验收标准已有测试覆盖）
- Step 4 完成后：将状态改为"已发布"

---

### Step 2：编码实现

**触发词**："开始编码" / "实现" / "写代码"

**AI 行为**：
1. 根据设计文档拆解编码任务，列出任务清单：
   - 按模块/文件组织
   - 标注依赖关系（哪些文件需要先创建）
2. 逐模块生成代码：
   - 先创建数据模型（model.rs）
   - 再创建业务逻辑（service.rs）
   - 然后创建接口层（handler.rs）
   - 最后创建入口和配置
3. 每完成一个文件后：
   - 运行 `cargo check` 确保编译通过
   - 运行 `cargo clippy` 检查代码质量
   - 提示开发者审查："以下代码已生成，请审查 [文件名]，确认无误后我继续下一个"
4. 使用 `templates/step2-implementation.md` 检查代码质量

**人可以做的事**：
- 修改任何 AI 生成的代码
- 自己编写核心逻辑，让 AI 处理辅助代码
- 指示 AI 重写某个部分（"这里改用 XX 方案"）
- 调整任务拆解粒度（"先只做模块 A，其他后面再说"）

**完成标志**：所有模块实现完成，`cargo check` 和 `cargo clippy` 无错误。

---

### Step 3：测试验证

**触发词**："开始测试" / "测试" / "写测试"

**AI 行为**：
1. 根据需求文档生成测试用例清单（`docs/requirements.md` → `templates/step3-testing.md`）
2. 编写测试代码：
   - 单元测试：与源代码同文件，`#[cfg(test)] mod tests`
   - 集成测试：`tests/` 目录
   - 文档测试：公开 API 的文档注释中的代码示例
3. 运行 `cargo test`，报告结果
4. 对于失败的测试，分析原因并修复
5. 主动识别遗漏的测试场景（边界条件、错误路径）
6. 使用 `templates/step3-checklist.md` 检查测试完整性

**人可以做的事**：
- 补充 AI 未覆盖的边界测试用例
- 修改 AI 生成的测试代码
- 跳过某些测试（"这个场景不需要测试"）
- 自己编写额外的集成测试

**完成标志**：所有测试通过，检查清单全部通过。

---

### Step 4：交付发布

**触发词**："准备发布" / "发布" / "发版"

**AI 行为**：
1. 运行发布前质量检查：
   - `cargo fmt --check`
   - `cargo check`
   - `cargo clippy`
   - `cargo test`
2. 分析 git 提交历史，生成 CHANGELOG 条目
3. 建议版本号增量（基于变更类型：feat → MINOR, fix → PATCH, breaking → MAJOR）
4. 生成发布摘要：版本号 + 变更内容 + 质量检查结果
5. 使用 `templates/step4-release.md` 逐项检查
6. 等待人确认后，辅助执行发布命令

**人可以做的事**：
- 编辑 CHANGELOG 内容
- 调整版本号
- 跳过发布步骤（"这次不发布"）
- 手动执行发布命令

**完成标志**：代码质量检查通过，CHANGELOG 已更新，版本号已更新。

---

## 编码规范

### 命名规范

| 类型 | 风格 | 示例 |
|------|------|------|
| 函数、方法、变量 | `snake_case` | `get_user`, `is_valid` |
| 类型、结构体、枚举 | `PascalCase` | `UserService`, `AuthError` |
| 常量、静态变量 | `SCREAMING_SNAKE_CASE` | `MAX_RETRIES`, `DEFAULT_TIMEOUT` |
| 生命周期参数 | 短小名称 | `'a`, `'b` |
| 类型参数 | 大写单字母 | `T`, `K`, `V` |

### 错误处理

- 使用 `Result<T, E>` 和 `Option<T>` 表达可能失败的操作
- 禁止在非测试代码中使用 `unwrap()` 或 `expect()`
- 自定义 Error 类型实现 `std::error::Error` trait
- 使用 `thiserror` crate 简化 Error 定义
- 错误消息使用中文，描述清晰

### 代码组织

- 每个模块一个文件（或 `mod.rs` + 子文件）
- 公开 API 必须有 `/// ` 文档注释
- 内部实现细节使用模块内部可见性
- `use` 语句按标准库、外部 crate、内部模块分组

### 提交消息规范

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

---

## 流程规则

1. 遵循 4 步流程：需求 → 编码 → 测试 → 发布
2. 每步完成后使用对应的检查清单确认
3. 不要跳步（除非开发者明确要求）
4. 交付件归档到 `release/` 目录
5. 代码变更范围最小化
6. 添加新功能时不影响原有功能

---

## 模板文件参考

| 文件 | 用途 | 使用时机 |
|------|------|----------|
| `templates/step1-requirements.md` | 需求文档模板 | Step 1 开始时 |
| `templates/step1-design.md` | 设计文档模板 | Step 1 需求确认后 |
| `templates/step1-checklist.md` | 需求与设计检查清单 | Step 1 完成时 |
| `templates/step2-implementation.md` | 编码实现检查清单 | Step 2 编码过程中 |
| `templates/step3-testing.md` | 测试文档模板 | Step 3 开始时 |
| `templates/step3-checklist.md` | 测试检查清单 | Step 3 完成时 |
| `templates/step4-release.md` | 发布检查清单 | Step 4 发布前 |
| `templates/changelog.md` | 变更日志模板 | Step 4 生成 CHANGELOG 时 |
