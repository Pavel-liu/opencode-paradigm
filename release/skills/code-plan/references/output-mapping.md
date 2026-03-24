# 输出映射规则：分析结果 → 范式模板

本文档定义了如何将源码分析结果映射为协作范式模板（requirements.md 和 design.md）的各个字段。

---

## requirements.md 字段映射

### 可自动填充的字段

| 字段 | 数据来源 | 填充规则 |
|------|---------|---------|
| 项目名称 | 构建配置 | CMake: `project(NAME)` / Maven: `<artifactId>` / pyproject: `[project] name` |
| 版本 | 构建配置 | 从构建配置提取版本号 |
| 日期 | 系统时间 | 当前日期 |
| 技术栈（当前） | 构建配置 + 依赖列表 | 列出当前使用的语言版本和主要依赖 |
| 功能需求 | 公开 API 分析 | 每个公开 API 生成一条 FR |
| 术语表 | 类型名称 + 文档注释 | 从代码中提取领域术语并解释 |
| 背景与目标 | 用户补充 | Step C 中用户回答 |
| 非功能需求 | 用户补充 + 源码推断 | 用户回答为主，可从错误处理模式推断可靠性需求 |
| 约束条件 | 用户补充 | Step C 中用户回答 |

### 功能需求生成规则

每个公开 API 生成一条功能需求，规则如下：

**ID 格式**: `FR-{NNN}`（从 001 递增）

**需求描述** = 语义化描述（不直接粘贴函数签名）

```
# 不好的描述（直接粘贴签名）
FR-001: int calculate_price(Product product, Discount discount)

# 好的描述（语义化）
FR-001: 根据商品信息和折扣规则计算最终价格
```

语义化转换规则：
1. 函数名 `calculate_price` → "计算最终价格"
2. 参数 `Product product` → "商品信息"
3. 参数 `Discount discount` → "折扣规则"
4. 返回值 `int` → 计算结果

**优先级**: 全部标注 `{{待确认}}`

**验收标准**: 采用**必测输入集矩阵**格式（替代单一示例值）

生成规则：
1. 根据函数签名和业务逻辑，构造覆盖正常值、边界值、零值、负值、大数的输入集合
2. 如果返回 `Result`，必须包含至少一个 Err 路径输入
3. 格式为：`必测输入集: {输入1→期望输出, 输入2→期望输出, ...}`

```
# 示例（数学库的 floor 函数）
| 验收标准 | 必测输入集: {3.7→3.0, -3.7→-4.0, 0.0→0.0, -0.0→0.0, 0.5→0.0, -3.0→-3.0, 大数(1e20)→1e20} |

# 示例（返回 Result 的函数）
| 验收标准 | 必测输入集: {正常输入→Ok(结果), 负值→Err(NegativeInput), 零值→Err(NonPositiveInput)} |
```

必测输入构造策略：
| 输入类别 | 适用函数类型 | 构造规则 |
|---------|------------|---------|
| 正常值 | 所有函数 | 从函数文档注释或名称推断典型输入 |
| 边界值 | 数值函数 | 0, 1, -1, MAX, MIN, 零点附近 |
| 零值/空值 | 所有函数 | 0, "", 空数组, None |
| 负值 | 数值函数 | -1, -0.5, 负边界 |
| 大数 | 数值函数 | 接近类型极限的值（如 i32::MAX） |
| Err 路径 | 返回 Result 的函数 | 触发每个 Error 变体的输入 |

### 功能需求分组

将 API 按模块分组，每组标注模块名：

```
## 功能需求

### 模块: 用户管理（UserService）

| ID | 需求描述 | 优先级 | 验收标准 |
|----|----------|--------|----------|
| FR-001 | {{语义化描述}} | {{待确认}} | {{待确认}} |
| FR-002 | ... | {{待确认}} | {{待确认}} |

### 模块: 订单处理（OrderService）

| ID | 需求描述 | 优先级 | 验收标准 |
|----|----------|--------|----------|
| FR-010 | ... | {{待确认}} | {{待确认}} |
```

---

## design.md 字段映射

### 可自动填充的字段

| 字段 | 数据来源 | 填充规则 |
|------|---------|---------|
| 设计概述 | 模块关系 | 一句话总结项目架构 |
| 架构设计 | 模块结构 | 推导 Rust 模块结构 |
| 接口设计 | 公开 API | 源码签名 → Rust fn 签名 |
| 核心数据结构 | 类型定义 | 源码类型 → Rust struct/enum |
| 技术选型 | 源码依赖 | 推荐对应的 Rust crate |
| 文件结构 | 项目结构 | 推导 Rust 项目文件布局 |
| 数据流 | 调用链 | 从分析中提取 |
| 错误处理策略 | 错误模式 | 源码模式 → Rust 方案 |
| 风险评估 | 复杂度分析 | 标注迁移风险点 |
| 测试策略 | 源码分析 | 自动生成测试覆盖规则 |

### 各字段详细填充规则

#### 设计概述

从模块关系总结为一句话：

```
{{模块数量}}个模块组成的{{架构风格}}系统，核心模块为{{被依赖最多的模块}}，
数据流从{{入口模块}}经{{业务模块}}到{{数据层}}。
```

架构风格判断：
- 分层架构（controller/service/repository）→ "分层架构"
- 微服务 → "微服务架构"
- 单体应用 → "单体架构"
- 库/工具集 → "工具库"

#### 架构设计

将源码模块结构转换为 Rust 推荐的模块结构：

```
# 源码结构
src/
├── controller/UserController.java
├── service/UserService.java
├── repository/UserRepository.java
└── model/User.java

# 推导的 Rust 结构
src/
├── main.rs              # 入口
├── handler/
│   └── user.rs          # HTTP handler（原 controller）
├── service/
│   └── user.rs          # 业务逻辑
├── repository/
│   └── user.rs          # 数据访问
└── model/
    └── user.rs          # 数据模型
```

命名转换：
- `Controller` → `handler`（HTTP 处理层）
- `Service` → `service`（业务逻辑层）
- `Repository` / `DAO` → `repository`（数据访问层）
- `Model` / `Entity` / `Domain` → `model`（数据模型）
- `Util` / `Helper` → `util`（工具）
- `Config` → `config`（配置）

#### 接口设计

将源码 API 签名转换为 Rust 签名，规则：

```
# Java → Rust
public User createUser(String name, String email)
→
pub fn create_user(name: &str, email: &str) -> Result<User, AppError>

# Python → Rust
def calculate_price(product: Product, discount: Discount) -> float
→
pub fn calculate_price(product: &Product, discount: &Discount) -> f64

# C → Rust
int add_item(struct Order *order, struct Item item)
→
pub fn add_item(order: &mut Order, item: Item) -> Result<i32, AppError>
```

通用转换规则：
- 返回值可能是错误的情况 → `Result<T, AppError>`
- 不可变输入参数 → `&T`
- 需要修改的参数 → `&mut T`
- 字符串 → `&str`（借用）或 `String`（所有权）
- 原始类型保持不变（int→i32, float→f64, bool→bool）
- 空值返回 → `Option<T>`

#### 核心数据结构

将源码类型转换为 Rust 类型：

```
# Java class → Rust struct
public class User {
    private String name;
    private int age;
    private List<String> tags;
}
→
#[derive(Debug, Clone)]
pub struct User {
    pub name: String,
    pub age: i32,
    pub tags: Vec<String>,
}
```

通用 derive 建议：
- `#[derive(Debug)]` — 几乎所有类型
- `#[derive(Clone)]` — 频繁传递的类型
- `#[derive(PartialEq)]` — 需要比较的类型
- `#[derive(Serialize, Deserialize)]` — 需要 JSON 序列化的类型
- `#[derive(Default)]` — 有默认值的类型

#### 技术选型

根据源码依赖自动推荐 Rust crate（详见各语言 references 中的技术选型表）：

映射规则：
1. 识别源码中使用的功能领域（HTTP、数据库、日志等）
2. 查找对应的 Rust crate
3. 格式化为技术选型表格（技术点、选择、理由、替代方案）

#### 文件结构规划

| 路径 | 用途 | 状态 |
|------|------|------|
| `src/main.rs` | 入口 | 新增 |
| `src/model/*.rs` | 数据模型 | 新增（从源码类型转换） |
| `src/service/*.rs` | 业务逻辑 | 新增（从源码业务层转换） |
| `src/handler/*.rs` | HTTP handler | 新增（如有 HTTP 层） |
| `src/repository/*.rs` | 数据访问 | 新增（如有数据层） |
| `src/error.rs` | 错误类型 | 新增 |
| `src/config.rs` | 配置 | 新增 |

#### 错误处理策略

根据源码错误处理模式推导：

| 源码模式 | Rust 方案 | 说明 |
|---------|----------|------|
| C 返回值检查（-1, NULL） | `Result<T, AppError>` | 定义 AppError enum |
| C++ 异常 | `Result<T, AppError>` + `thiserror` | 异常→错误传播 |
| Java checked exception | `Result<T, E>` + `?` | 定义对应错误变体 |
| Java unchecked exception | `panic!` 或 `unwrap()`（谨慎） | 确实不可恢复的情况 |
| Python try/except | `Result<T, E>` + `?` | 异常→错误传播 |
| Python ValueError | `AppError::Validation(String)` | 参数验证错误 |

#### 风险评估

自动标注的迁移风险点：

| 风险 | 检测条件 | 严重程度 |
|------|---------|---------|
| 不安全操作 | 源码中大量指针运算/unsafe | 高 |
| 全局状态 | 模块级全局变量 | 中 |
| 反射/动态特性 | Java 反射、Python getattr | 高 |
| 平台相关代码 | 条件编译、平台检测 | 高 |
| 复杂继承层次 | 多层继承、钻石继承 | 中 |
| 外部 C 库依赖 | 通过 FFI 调用 C 库 | 中 |
| 宏/模板元编程 | C 预处理器宏、C++ 模板 | 中 |
| 大量动态类型 | Python 无类型注解 | 中 |

#### 测试策略（自动生成）

在 design.md 中自动生成测试策略章节，基于源码分析结果制定覆盖规则：

```
## 测试策略

### 覆盖规则
- 每个公共函数至少 3 个测试用例（正常值、边界值、零值/负值）
- 每个 `Result` 返回的函数至少 1 个 Err 路径测试（覆盖所有 Error 变体）
- 每个 `Option` 返回的函数至少 1 个 `None` 路径测试
- Error 类型：Display 输出验证、Debug 非空验证、PartialEq 一致性验证

### 恒等式测试（如适用）
{{根据源码中的数学/逻辑关系自动推断}}
- 例：sin²(x) + cos²(x) = 1.0
- 例：sqrt(x²) = |x|
- 例：exp(log(x)) = x（x > 0）

### 算法保真测试
- 与源码的已知输出对比（如源码有测试用例或文档示例）
- 边界行为一致性（如除零、溢出的处理方式）

### 性能测试（如非功能需求有要求）
- 使用 criterion.rs 进行 benchmark
- 对比算法复杂度而非绝对数值
```

覆盖规则生成逻辑：
1. 统计源码中所有公共函数 → 生成"每个公共函数至少 3 个测试"
2. 检测返回类型为 Result/Error 的函数 → 生成"Err 路径测试"规则，并列出所有 Error 变体
3. 检测数学/逻辑恒等式 → 生成恒等式测试建议
4. 检测非功能需求中的性能要求 → 生成 benchmark 策略

#### 错误类型 Display 实现提取

当源码中存在错误消息字符串时，从源码提取并映射到 Rust Display impl：

**提取来源**：
- C: `fprintf(stderr, "错误消息")`, `strerror(errno)`, 自定义错误字符串
- C++: `throw std::runtime_error("错误消息")`, 异常的 `what()` 内容
- Java: `throw new Exception("错误消息")`, 异常的 `getMessage()` 内容
- Python: `raise ValueError("错误消息")`, Exception 的 `str()` 内容

**生成格式**：
```rust
impl std::fmt::Display for {{ErrorTypeName}} {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            Self::Variant1 => write!(f, "{{从源码提取的中文错误消息}}"),
            Self::Variant2 => write!(f, "{{从源码提取的中文错误消息}}"),
            // ...每个变体对应一条
        }
    }
}
```

**必需 trait 列表**（根据源码分析自动推导）：
- `Debug` — 所有 Error 类型必须
- `Display` — 所有 Error 类型必须
- `Clone` — 如果源码中错误对象被复制传递
- `PartialEq` — 如果源码中有错误类型比较
- `std::error::Error` — 所有 Error 类型必须

#### 非功能需求生成规则

**性能需求**（可静态验证的表述）：

```
| 性能 | 算法复杂度与源码等价（具体：{{从算法分析推断的复杂度}}） |
```

复杂度推断规则：
| 源码模式 | 推断的复杂度 | 示例 |
|---------|------------|------|
| 单次循环 | O(n) | 遍历数组/列表 |
| 嵌套循环 | O(n²) | 冒泡排序 |
| 哈希查找 | O(1) / O(n) | dict/map 访问 |
| 二分查找 | O(log n) | 有序数组搜索 |
| 递归 | O(2^n) 或 O(n) | 视递归结构而定 |
| 树遍历 | O(n) / O(log n) | 视树结构而定 |

**安全需求**（基于源码分析自动推断）：
| 检测条件 | 自动生成的安全需求 |
|---------|-----------------|
| 存在手动内存管理（malloc/free） | "Rust 实现应消除所有手动内存操作，使用所有权系统" |
| 存在 unchecked 类型转换 | "Rust 实现应消除所有 unsafe 类型转换" |
| 存在固定大小缓冲区操作 | "Rust 实现应使用边界检查的容器替代固定缓冲区" |
| 存在外部输入直接使用 | "Rust 实现应对所有外部输入进行验证和清理" |
