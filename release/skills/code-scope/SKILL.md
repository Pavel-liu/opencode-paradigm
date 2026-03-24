# Code Scope - 项目扫描、依赖分析与调用链追踪

> 扫描 C/C++/Java/Python 项目，识别语言、构建系统、模块结构、依赖关系和调用链。支持 LSP 语义增强模式。作为其他 code-* 系列 Skill 的基础。

## 触发条件

- "分析这个项目" / "项目结构是什么"
- "这个代码库做了什么" / "了解这个项目"
- "分析依赖关系" / "谁调用了这个函数"
- "调用链分析" / "列出模块"

## 工作流

### Step 1: 语言检测与项目扫描

1. 用 `read` 读取项目根目录，获取文件树
2. 识别文件扩展名分布（`.c`, `.cpp`, `.h`, `.java`, `.py`）
3. 检测构建系统：
   - `CMakeLists.txt`, `Makefile`, `configure.ac` → C/C++
   - `pom.xml`, `build.gradle`, `*.java` → Java
   - `setup.py`, `pyproject.toml`, `requirements.txt`, `*.py` → Python
   - `Cargo.toml` → 已是 Rust 项目
4. 提取项目元信息（名称、版本、依赖列表）
5. 统计源码文件数和总行数

输出项目概览：

```
## 项目概览
- 项目名称: {{从构建配置提取}}
- 主要语言: {{检测到的语言}}
- 构建系统: {{CMake / Maven / Gradle / pip / Makefile}}
- 源码规模: {{文件数}} 个源文件，约 {{行数}} 行
```

### Step 2: 编译与测试分析（必须执行）

**⛔ 此步骤不可跳过。必须至少尝试编译，失败时必须向用户报告并等待确认。**

执行逻辑：

1. **必须执行 2a 编译检测**，根据 Step 1 检测到的构建系统选择对应命令
2. 编译成功 → 记录结果，继续 2b
3. 编译失败 → **必须暂停，向用户展示错误信息，询问"编译失败，是否跳过编译和测试分析继续？"，等待用户回复后再继续**
4. 用户选择跳过 → 记录失败原因，跳到 Step 3
5. 用户选择不跳过 → 结束分析，让用户先修复编译问题

#### 2a: 编译检测

根据 Step 1 检测到的构建系统，**必须执行**以下对应命令：

| 构建系统 | 命令 | 判断依据 |
|---------|------|---------|
| CMake | `cmake -B build/ 2>&1` | exit code 0 |
| Make | `make 2>&1` | exit code 0 |
| Maven | `mvn compile -q 2>&1` | exit code 0 |
| Gradle | `gradle compile -q 2>&1` | exit code 0 |
| pip | 跳过（Python 无编译步骤），直接进入 2b | — |
| Cargo | `cargo check 2>&1` | exit code 0 |
| 未识别 | 向用户报告"未识别构建系统"，询问用户手动指定编译命令或跳过 | — |

- 编译成功 → 记录"项目可编译"，**Step 3 的 LSP 检测可直接跳过（LSP 一定可用）**，继续 2b
- 编译失败 → **立即暂停，输出错误信息，等待用户决策**

#### 2b: 测试用例收集（编译成功后必须执行）

根据语言自动检测测试框架，**必须执行**收集命令：

| 语言 | 检测依据 | 收集命令 | 执行命令 |
|------|---------|---------|---------|
| Python | `pytest` in `pyproject.toml`/`requirements.txt` | `pytest --co -q 2>&1` | `pytest --tb=short -q 2>&1` |
| Java | `junit` in `pom.xml` | `mvn test -Dtest=TestName -DfailIfNoTests=false 2>&1` | `mvn test 2>&1` |
| C/C++ | `enable_testing()` in CMakeLists.txt | `ctest -N 2>&1` | `ctest --output-on-failure 2>&1` |
| Go | `*_test.go` 文件存在 | 跳过收集 | `go test -v 2>&1` |
| 未识别 | 无测试框架特征 | 向用户报告"未识别测试框架"，询问用户手动指定或跳过 | — |

**收集阶段**（只收集，不执行）：
- 执行收集命令，获取所有测试用例名称
- 收集失败 → **暂停，向用户报告错误，询问是否跳过测试分析**

**执行阶段**（收集成功后必须执行）：
- 执行测试命令，获取每个用例的通过/失败状态
- 执行失败 → 记录失败信息，不阻断流程（测试失败是正常的分析输入）

#### 2c: 解析测试数据

从测试输出中提取以下信息，注入后续步骤：

**从测试名提取功能需求**：
```
test_user_creation_with_invalid_email_returns_error
→ FR-003: 使用无效邮箱创建用户时应返回错误
```

**从 PASSED 测试提取验收标准**：
```
test_floor_positive_number → 必测输入集: {3.7→3.0, 0.5→0.0, -3.7→-4.0}
```

**从 FAILED 测试提取错误场景需求**：
```
test_negative_exponent_raises_error → 错误处理: 负指数应返回 MathError::NegativeExponent
```

**从测试分类推断优先级**：
- `test_*_integration_*` / `*IT` → 中优先级（集成测试）
- `test_*_e2e_*` / `*E2E` → 低优先级（端到端）
- 其余 → 高优先级（单元测试，核心逻辑）

#### 2d: 输出编译与测试报告

```
## 编译与测试分析

- 编译状态: {{成功/失败（失败原因）}}
- 测试框架: {{pytest / JUnit / CTest / Go test}}
- 测试用例总数: {{N}}
- 通过: {{N}} / 失败: {{N}}
- 失败用例（已提取为需求）:
  - test_xxx FAILED: {{失败信息}}
  - test_yyy FAILED: {{失败信息}}
```

### Step 3: LSP 可用性检测（必须执行）

**此步骤不可跳过。** 在进行任何分析之前，必须先检测 LSP 是否可用。

执行以下命令：

```
lsp_symbols(filePath="项目根目录/入口文件", scope="document")
```

- 如果返回了符号列表 → **LSP 可用，后续步骤必须使用 LSP 工具**
- 如果返回错误或空结果 → **LSP 不可用，回退到 grep/ast_grep 模式**

**LSP 可用时，后续步骤中凡是 LSP 能做的操作，必须使用 LSP，不得回退到 grep。**

LSP 提供而 grep/ast_grep 无法替代的能力：
- `lsp_find_references` → 精确的跨文件引用解析（非文本匹配，不会误匹配注释和字符串中的同名文本）
- `lsp_symbols(scope='workspace')` → 全局符号索引
- `lsp_goto_definition` → 跳转到定义位置

### Step 4: 模块结构分析

根据语言使用对应工具：

**模块边界识别**：
- C/C++: `.h`/`.c` 文件对，namespace
- Java: package 目录，class/interface
- Python: 文件/目录，class/function

**公开 API 提取** — 用 `ast_grep_search`：
- C: `void $NAME($$$) { $$$ }`
- C++: `$RET $CLASS::$NAME($$$) { $$$ }`
- Java: `public $RET $NAME($$$) { $$$ }`
- Python: `def $NAME($$$): $$$`

**数据类型提取** — 用 `ast_grep_search`：
- C: `struct $NAME { $$$ }`, `typedef $$$`
- C++: `class $NAME { $$$ }`, `template <$$$> class $NAME { $$$ }`
- Java: `class $NAME { $$$ }`, `interface $NAME { $$$ }`, `enum $NAME { $$$ }`
- Python: `class $NAME($$$): $$$`, `@dataclass`

**依赖关系** — 用 `grep` 搜索 import/include 语句

**错误处理模式** — 用 `ast_grep_search` 或 `grep`

**文档注释** — 用 `grep` 搜索 doc comment

### Step 5: 依赖关系分析

**LSP 模式（LSP 可用时必须使用）**：
1. 对每个模块的核心类型/函数，调用 `lsp_find_references` 获取精确引用位置
2. 从引用位置反推依赖方向
3. 用 `lsp_symbols(scope='workspace')` 获取全局符号索引

**grep 模式（LSP 不可用时回退）**：
- C/C++: `#include "..."`（项目内依赖）
- Java: `import com.xxx.*`（包依赖）
- Python: `from xxx import yyy` / `import xxx`

输出依赖矩阵：

```
## 依赖矩阵

| 模块 | 依赖的模块 | 被依赖次数 | 外部依赖 |
|------|-----------|-----------|---------|
| UserService | Repository, Config | 5 | jackson, slf4j |
| OrderService | UserService, Repository | 3 | jackson |
```

### Step 6: 调用链分析

对用户指定的模块或函数，追踪调用链：

**LSP 模式（LSP 可用时必须使用）**：
1. 定位目标函数的文件路径和位置
2. 调用 `lsp_find_references(file, line, character)` 获取所有引用
3. 对每个引用点，继续向上追踪调用者
4. 构建完整调用树

**grep 模式（LSP 不可用时回退）**：
1. 搜索目标函数名在所有文件中的出现
2. 区分定义位置和调用位置
3. 递归追踪调用者

输出调用链：

```
## 调用链: {{函数名}}

main() → handle_request() → UserService.create_user()
                                       ├── UserRepository.save()
                                       └── Validator.validate()
                                             └── EmailService.send()
```

### Step 7: 循环依赖检测

检查模块间是否存在循环依赖：

```
## 循环依赖检测

{{如果存在}}:
⚠️ 发现循环依赖: A → B → C → A
建议: 提取共享接口到独立模块
```

### Step 8: 输出模块清单

```
## 模块清单

| # | 模块名 | 文件数 | 公开 API 数 | 类型定义数 | 职责描述 | 迁移优先级建议 |
|---|--------|--------|-------------|-----------|---------|--------------|
| 1 | {{模块名}} | {{N}} | {{N}} | {{N}} | {{从代码和注释推断}} | {{建议}} |
```

迁移优先级建议规则：
- 核心数据结构 → 高（被其他模块依赖最多）
- 业务逻辑模块 → 中
- 工具/辅助模块 → 低
- 平台相关/IO 模块 → 需要特别关注

### Step 9: 用户确认

询问用户：
1. "项目概览是否正确？"
2. "请选择要深入分析的模块（输入编号，如 1,3,5 或 all）"

## 输出

- 项目概览报告
- 依赖矩阵
- 调用链报告
- 循环依赖检测
- 模块清单表格
- 用户选择的模块范围

## 能力边界

**支持**: C, C++, Java, Python 模块级结构分析
**不支持**: 运行时分析、动态代码生成、GPU/嵌入式、UI/前端

## 与其他 Skill 的关系

- **code-plan**: 消费本 Skill 的分析结果，与用户交互讨论迁移范围和规格，生成 requirements.md 和 design.md
