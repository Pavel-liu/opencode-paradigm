# Code Plan - Rust 迁移规划与文档生成

> 消费 code-scope 的分析结果，与用户交互讨论 Rust 迁移范围、目标、规格和质量保障方法，最终生成与 AI 协作范式兼容的 requirements.md 和 design.md。

## 触发条件

- "生成需求文档" / "生成 design.md"
- "准备迁移到 Rust" / "生成迁移方案"
- "迁移规划" / "Rust 迁移计划"
- "提取需求" / "生成 requirements"
- 提供了 code-scope 的分析结果

## 前置条件

推荐先运行 code-scope 获取项目分析结果（模块清单、依赖矩阵、编译与测试报告）。
如果未运行，本 Skill 会先执行轻量级扫描（仅目录结构 + 文件头读取），不做完整的 ast_grep 分析。

## 工作流

### Step 1: 收集分析数据

**⛔ 此步骤不可跳过。**

如果用户提供了 code-scope 的输出：
- 直接使用模块清单、项目概览、编译与测试报告

如果未提供：
- 执行轻量级扫描（仅目录结构 + 文件头读取）
- 不做完整的 ast_grep 分析（避免重复工作）

确认已获取以下数据：
- [ ] 项目概览（语言、构建系统、规模）
- [ ] 模块清单（模块名、文件数、公开 API、职责）
- [ ] 依赖矩阵（模块间依赖关系）
- [ ] 编译与测试报告（如有）

### Step 2: 用户确认迁移范围（必须交互）

**⛔ 此步骤不可跳过。必须与用户交互确认后才能继续。**

向用户展示以下信息并等待确认：

```
## 迁移范围确认

基于 code-scope 分析结果，项目包含 {{N}} 个模块：

| # | 模块名 | 公开 API 数 | 职责 | 建议优先级 |
|---|--------|------------|------|-----------|
| 1 | {{模块名}} | {{N}} | {{职责}} | {{高/中/低}} |

请确认：
1. **迁移范围**：全部迁移 / 选择部分模块（输入编号）
2. **迁移目标**：为什么要用 Rust 重写？（性能、安全、跨平台、学习...）
3. **非功能需求**：有特殊性能、安全、兼容性要求吗？
4. **约束条件**：有技术或时间限制吗？
5. **已知问题**：源码中有已知 bug 或技术债务吗？
```

**必须等待用户回复后才能继续 Step 3。**

### Step 3: 生成 requirements.md

输出路径：`{{源码项目}}/docs/requirements.md`

填充规则（详见 `references/output-mapping.md`）：

| 字段 | 填充方式 |
|------|---------|
| 项目名称 | 从构建配置自动提取 |
| 功能需求 | 每个公开 API → 一条 FR，验收标准采用**必测输入集矩阵** |
| Error 类型需求 | 显式列出所有变体名和必需 trait |
| 非功能需求 | 用户补充（Step 2）+ 源码推断（性能用算法复杂度等价表述） |
| 技术栈 | 从构建配置自动提取 |

**功能需求生成规则**：

- **ID 格式**: `FR-{NNN}`（从 001 递增）
- **需求描述** = 语义化描述（不直接粘贴函数签名）
- **优先级**: 根据用户 Step 2 的确认填写，未确认的标注 `{{待确认}}`
- **验收标准**: 采用**必测输入集矩阵**格式

```
# 示例
| ID | 需求描述 | 优先级 | 验收标准 |
|----|----------|--------|----------|
| FR-001 | 根据商品信息和折扣规则计算最终价格 | 高 | 必测输入集: {正常商品+折扣→正确价格, 零折扣→原价, 负折扣→Err(InvalidDiscount)} |
```

**Error 类型需求生成规则**：

- 从源码错误处理模式提取所有 Error 变体
- 每个变体标注必需 trait：`Debug`（必须）、`Display`（必须）、`std::error::Error`（必须）
- 从源码错误消息字符串提取 Display 实现内容

### Step 4: 生成 design.md

输出路径：`{{源码项目}}/docs/design.md`

**⛔ 生成 design.md 时，必须查阅对应语言的参考文档获取映射表。**

根据源语言查阅：
- C/C++ → `references/c-cpp-analysis.md`
- Java → `references/java-analysis.md`
- Python → `references/python-analysis.md`

填充规则：

| 字段 | 填充方式 | 数据来源 |
|------|---------|---------|
| 设计概述 | 模块关系总结 | code-scope 模块清单 |
| 架构设计 | 源码模块结构 → Rust 目录结构 | code-scope + 语言映射表 |
| 接口设计 | 源码签名 → Rust fn 签名 | code-scope 公开 API + 语言映射表 |
| 核心数据结构 | 源码类型 → Rust struct/enum | code-scope 类型定义 + 语言映射表 |
| 技术选型 | 源码依赖 → 推荐 Rust crate | code-scope 外部依赖 + 语言映射表 |
| 错误处理策略 | 源码模式 → Rust Result/Option | code-scope 错误模式 + 语言映射表 |
| 测试策略 | 自动生成覆盖规则 | code-scope 编译与测试报告 |
| 风险评估 | 自动标注迁移风险点 | code-scope 复杂度分析 + 语言映射表 |

**接口设计转换规则**：

```
# Java → Rust
public User createUser(String name, String email)
→ pub fn create_user(name: &str, email: &str) -> Result<User, AppError>

# Python → Rust
def calculate_price(product: Product, discount: Discount) -> float
→ pub fn calculate_price(product: &Product, discount: &Discount) -> f64

# C → Rust
int add_item(struct Order *order, struct Item item)
→ pub fn add_item(order: &mut Order, item: Item) -> Result<i32, AppError>
```

通用转换规则：
- 返回值可能是错误的情况 → `Result<T, AppError>`
- 不可变输入参数 → `&T`
- 需要修改的参数 → `&mut T`
- 字符串 → `&str`（借用）或 `String`（所有权）
- 空值返回 → `Option<T>`

**技术选型生成规则**：

根据源码使用的外部库，查阅语言映射表中的"技术选型建议"章节，生成：

| 源语言库 | 推荐 Rust crate | 理由 |
|-----------|----------------|------|
| {{源库名}} | {{Rust crate}} | {{理由}} |

**风险评估生成规则**：

自动标注迁移风险点：

| 风险 | 检测条件 | 严重程度 | 建议 |
|------|---------|---------|------|
| 不安全操作 | 源码中大量指针运算/unsafe | 高 | 需要仔细设计所有权模型 |
| 全局状态 | 模块级全局变量 | 中 | 使用 Mutex/RwLock 或重构为消息传递 |
| 反射/动态特性 | Java 反射、Python getattr | 高 | 需要重新设计，Rust 无反射 |
| 复杂继承层次 | 多层继承、钻石继承 | 中 | 转换为 trait + 组合 |

**测试策略生成规则**：

```
## 测试策略

### 覆盖规则
- 每个公共函数至少 3 个测试用例（正常值、边界值、零值/负值）
- 每个 Result 返回的函数至少 1 个 Err 路径测试（覆盖所有 Error 变体）
- 每个 Option 返回的函数至少 1 个 None 路径测试
- Error 类型：Display 输出验证、Debug 非空验证、PartialEq 一致性验证

### 算法保真测试
- 与源码的已知输出对比（如源码有测试用例或文档示例）
- 边界行为一致性（如除零、溢出的处理方式）
```

### Step 5: 用户审核与后续指引

生成完成后，向用户展示摘要并等待确认：

```
## 生成完成

已生成：
- docs/requirements.md — 需求文档（{{N}} 条功能需求）
- docs/design.md — 设计文档（{{N}} 个模块的架构设计）

请审核以下内容：
1. 检查并补充标记为 {{待确认}} 的内容
2. 确认技术选型是否符合预期
3. 确认风险评估是否遗漏

审核通过后：
1. 用 AI 协作范式的 AGENTS.md 初始化 Rust 项目
2. 输入"开始编码"进入范式 Step 2
```

**必须等待用户确认审核完成。**

## 输出

- `docs/requirements.md` — 需求文档
- `docs/design.md` — 设计文档

## 能力边界

**支持**: C, C++, Java, Python → Rust 的迁移规划
**不支持**: 运行时分析、动态代码生成、GPU/嵌入式、UI/前端

## 与其他 Skill 的关系

- **code-scope**: 提供模块清单、依赖矩阵、编译与测试报告（推荐先运行）
- **AI 协作范式**: 生成的 requirements.md 和 design.md 直接兼容范式模板格式，可直接进入范式 Step 2
