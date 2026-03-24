# AI 与人协作开发范式（Rust + AI Agent）

为 Rust 开发者设计的 AI 辅助开发流程脚手架。基于 **Harness Engineering** 理念，将模板文件复制到你的 Rust 项目中，用 AI 工具（OpenCode / Claude Code）打开，即可进入结构化的 4 步协作流程。

## 设计理念

基于 2026 年 Harness Engineering 最佳实践（OpenAI Codex、Anthropic、Martin Fowler）：

- **AI 引导，人做决策**：AI 提出问题和建议，所有最终决策由开发者确认
- **机械性约束 > 文档性规则**：用 Linter 和脚本强制执行架构约束，而非仅靠文档描述
- **跨会话连续性**：通过进度文件和决策日志，Agent 在上下文重置后可恢复进度
- **自检与自修复**：Agent 每完成一个模块先自检（编译/Lint/架构/需求覆盖），通过后再报告
- **自改进飞轮**：Agent 在工作中发现范式缺陷时记录反馈，每轮发布后审核改进
- **轻量级**：纯文档 + Shell 脚本，无额外依赖

## 项目结构（两部分）

**1. AI 协作范式（主体）**：4 步流程模板 + 验证脚本 + Git Hook + Harness 增强
**2. 代码分析 Skill（辅助）**：从已有项目生成迁移规划文档，降低迁移到范式的门槛

## 4 步协作流程

```
  Step 1              Step 2             Step 3             Step 4
需求澄清与设计  -->  编码实现      -->  测试验证      -->  交付发布
   "想清楚"            "写代码"           "验成果"           "交成果"

 AI: 引导提问          AI: 生成代码       AI: 编写测试       AI: 检查+生成CHANGELOG
 人: 确认需求          人: 审查调整       人: 补充用例       人: 审核发布

 自检: 文档质量        自检: 编译/Lint     自检: 测试诊断     自检: 漂移/熵检测
       ↓ 进度追踪         ↓ 架构约束         ↓ FR覆盖检查       ↓ 飞轮改进
```

| 步骤 | 你做什么 | AI 做什么 | Harness 保障 | 输出 |
|------|----------|-----------|-------------|------|
| Step 1 | 回答问题、确认文档 | 结构化提问、生成需求和设计文档 | 文档自检 + 可执行清单 | `docs/requirements.md`、`docs/design.md` |
| Step 2 | 审查代码、调整实现 | 按模块生成代码、自检后报告 | 架构约束 + 自纠正循环 | 源代码文件 |
| Step 3 | 补充测试用例 | 生成测试、失败自诊断、报告 | 漂移检测 + FR 覆盖 | 测试代码 |
| Step 4 | 审核发布内容 | 质量检查、生成 CHANGELOG | 熵检测 + 飞轮审核 | 版本号和 CHANGELOG |

## 快速开始

### 方式一：使用初始化脚本（推荐）

```bash
# 在你的 Rust 项目根目录执行
bash /path/to/opencode-paradigm/scripts/init.sh
```

脚本会自动复制：AGENTS.md、agents/ 指令目录、templates/、scripts/、Git Hooks、进度文件。

### 方式二：手动复制

1. 将 `opencode-template/AGENTS.md` 和 `opencode-template/agents/` 复制到项目根目录
2. 将 `templates/` 下所有 `.md` 文件复制到项目的 `templates/` 目录
3. 将 `scripts/` 下的验证脚本复制到项目的 `scripts/` 目录
4. 用 AI 工具打开项目，输入"开始需求分析"

## 目录结构

```
opencode-paradigm/
├── README.md                          # 本文件
├── opencode-template/                 # AI Agent 配置
│   ├── AGENTS.md                      # 精简路由表（~60 行）
│   └── agents/                        # 按需加载的指令文件
│       ├── step1-instructions.md      # Step 1 行为 + 文档自检协议
│       ├── step2-instructions.md      # Step 2 行为 + 自纠正循环
│       ├── step3-instructions.md      # Step 3 行为 + 测试失败自诊断
│       ├── step4-instructions.md      # Step 4 行为 + 飞轮审核协议
│       ├── coding-standards.md        # 编码规范
│       ├── rules.md                   # 流程规则 + 模板/脚本索引
│       └── progress-protocol.md       # 跨会话进度管理协议
├── templates/                         # 流程模板文件
│   ├── step1-requirements.md          # 需求文档模板
│   ├── step1-design.md                # 设计文档模板
│   ├── step1-checklist.md             # 需求与设计检查清单
│   ├── step2-implementation.md        # 编码实现检查清单
│   ├── step3-testing.md               # 测试文档模板
│   ├── step3-checklist.md             # 测试检查清单
│   ├── step4-release.md               # 发布检查清单
│   ├── changelog.md                   # CHANGELOG 模板
│   ├── decisions.md                   # 决策日志模板（跨会话记忆）
│   └── feedback.md                    # 范式反馈模板（自改进飞轮）
├── scripts/                           # 验证与工具脚本
│   ├── init.sh                        # 初始化脚本
│   ├── verify-checklist.sh            # 可执行检查清单验证
│   ├── check-arch.sh                  # 架构约束强制检查
│   ├── check-drift.sh                 # 需求/设计/代码漂移检测
│   ├── check-entropy.sh               # 代码熵检测（质量退化预警）
│   ├── progress.sh                    # 进度查看与管理
│   ├── step1-clarify.sh               # Step 1 引导
│   ├── step2-implement.sh             # Step 2 引导
│   ├── step3-test.sh                  # Step 3 引导
│   ├── step4-release.sh               # Step 4 引导
│   └── hooks/                         # Git Hooks
│       ├── pre-commit                 # fmt + check + 架构约束
│       ├── commit-msg                 # Conventional Commits 验证
│       └── pre-push                   # clippy + test + 熵检测
└── skills/                            # 代码分析 Skill（可选）
    ├── code-scope/SKILL.md            # 项目扫描分析
    └── code-plan/                     # 迁移规划
        ├── SKILL.md
        └── references/                # 语言映射表
```

## Harness Engineering 增强

相比传统的 4 步流程，本范式增加了以下 Harness 层：

### 上下文工程

| 特性 | 说明 |
|------|------|
| **AGENTS.md 精简路由** | ~60 行路由表，按需加载步骤指令，避免上下文窗口浪费 |
| **按需加载** | 触发 Step N 时才读取 `agents/stepN-instructions.md`，节省 token |
| **跨会话恢复** | `docs/.progress.json` 记录进度，新会话自动恢复 |
| **决策记忆** | `docs/decisions.md` 记录已做决策和被否决方案 |

### 架构约束

| 特性 | 说明 |
|------|------|
| **check-arch.sh** | 解析 `use crate::` 导入，验证模块依赖方向，违规时输出纠正指令 |
| **pre-commit 集成** | 提交时自动检查架构约束，违规则拦截 |
| **循环依赖检测** | 自动检测模块间循环导入 |
| **unwrap 检查** | 检测非测试代码中的 unwrap()/expect() 使用 |

### 反馈循环

| 特性 | 说明 |
|------|------|
| **Agent 自检协议** | 每个模块完成后：编译→Lint→架构→需求覆盖，3轮自修复 |
| **测试失败自诊断** | cargo test 失败时自动分析原因、尝试修复、3轮后请求协助 |
| **可执行检查清单** | `verify-checklist.sh` 将 markdown 检查项映射为自动化验证 |

### 漂移与熵管理

| 特性 | 说明 |
|------|------|
| **check-drift.sh** | 检测需求↔测试、设计↔代码、CHANGELOG↔git 的一致性 |
| **check-entropy.sh** | 扫描 TODO 累积、调试代码残留、文档覆盖、测试密度 |
| **pre-push 集成** | 推送前运行熵检测（仅警告不阻止） |
| **飞轮审核** | Step 4 结束后 Agent 汇总范式改进建议供审核 |

## 验证脚本说明

| 脚本 | 用途 | 使用时机 |
|------|------|----------|
| `verify-checklist.sh <1-4>` | 自动验证每个步骤的检查清单 | 每步完成时 |
| `check-arch.sh` | 模块依赖方向 + 循环依赖 + unwrap 检查 | Step 2 编码中 / pre-commit |
| `check-drift.sh tests` | FR-xxx 需求与测试覆盖对比 | Step 3 完成时 |
| `check-drift.sh structure` | design.md 文件规划与实际代码对比 | Step 4 发布前 |
| `check-drift.sh changelog` | CHANGELOG 与 git log 对比 | Step 4 发布前 |
| `check-entropy.sh` | 代码质量退化信号扫描 | Step 4 / pre-push |
| `progress.sh` | 查看/重置项目进度 | 任意时刻 |

## Git Hooks

| Hook | 检查内容 |
|------|----------|
| `pre-commit` | `cargo fmt --check` + `cargo check` + `check-arch.sh` |
| `commit-msg` | Conventional Commits 格式验证 |
| `pre-push` | `cargo clippy` + `cargo test` + `check-entropy.sh`(警告) |

## 代码分析 Skill（可选）

| Skill | 触发条件 | 功能 |
|-------|---------|------|
| `code-scope` | "分析这个项目" / "项目结构是什么" | 扫描项目结构、依赖关系、编译测试分析 |
| `code-plan` | "生成需求文档" / "准备迁移到 Rust" | 消费 code-scope 结果，生成 requirements.md 和 design.md |

**典型用法**：已有 C/C++/Java/Python 项目，想迁移到 Rust：
1. 运行 code-scope 分析源码
2. 运行 code-plan 生成需求和设计文档
3. 用生成的文档进入范式 Step 2 开始编码
