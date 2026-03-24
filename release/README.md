# AI 与人协作开发范式（Rust + OpenCode）

为 Rust 开发者设计的 AI 辅助开发流程脚手架。将模板文件复制到你的 Rust 项目中，用 OpenCode 打开，即可进入结构化的 4 步协作流程。

## 项目结构（两部分）

**1. AI 协作范式（主体）**：4 步流程模板 + 脚本 + Git Hook
**2. 代码分析 Skill（辅助）**：从已有项目生成迁移规划文档，降低迁移到范式的门槛

## 4 步协作流程

```
  Step 1              Step 2             Step 3             Step 4
需求澄清与设计  -->  编码实现      -->  测试验证      -->  交付发布
   "想清楚"            "写代码"           "验成果"           "交成果"

 AI: 引导提问          AI: 生成代码       AI: 编写测试       AI: 检查+生成CHANGELOG
 人: 确认需求          人: 审查调整       人: 补充用例       人: 审核发布
```

| 步骤 | 你做什么 | AI 做什么 | 输出 |
|------|----------|-----------|------|
| Step 1 | 回答问题、确认文档 | 结构化提问、生成需求和设计文档 | `docs/requirements.md`、`docs/design.md` |
| Step 2 | 审查代码、调整实现 | 按模块生成代码、自动检查质量 | 源代码文件 |
| Step 3 | 补充测试用例 | 生成测试、运行测试、报告结果 | 测试代码 |
| Step 4 | 审核发布内容 | 质量检查、生成 CHANGELOG | 更新后的版本号和 CHANGELOG |

## 快速开始

### 方式一：手动复制（推荐）

1. 将 `opencode-template/AGENTS.md` 复制到你的 Rust 项目根目录
2. 将 `templates/` 下的所有 `.md` 文件复制到你项目的 `docs/` 目录（或 `templates/` 目录）
3. 用 OpenCode 打开你的 Rust 项目
4. 输入"开始需求分析"，开始第一步

### 方式二：使用初始化脚本

```bash
# 在你的 Rust 项目根目录执行
bash /path/to/opencode-paradigm/scripts/init.sh
```

脚本会自动复制模板文件和配置。

## 目录结构

```
opencode-paradigm/
├── AGENTS.md                  # 脚手架项目本身的 OpenCode 配置
├── README.md                  # 本文件
├── templates/                 # 流程模板文件（复制到目标项目使用）
│   ├── step1-requirements.md  # Step 1：需求文档模板
│   ├── step1-design.md        # Step 1：设计文档模板
│   ├── step1-checklist.md     # Step 1：需求与设计检查清单
│   ├── step2-implementation.md # Step 2：编码实现检查清单
│   ├── step3-testing.md       # Step 3：测试文档模板
│   ├── step3-checklist.md     # Step 3：测试检查清单
│   ├── step4-release.md       # Step 4：发布检查清单
│   └── changelog.md           # CHANGELOG 模板
├── opencode-template/         # OpenCode 配置模板
│   └── AGENTS.md              # 复制到目标项目根目录
├── scripts/                   # 工具脚本（可选）
│   ├── init.sh                # 初始化脚本
│   ├── step1-clarify.sh       # Step 1 引导
│   ├── step2-implement.sh     # Step 2 引导
│   ├── step3-test.sh          # Step 3 引导
│   ├── step4-release.sh       # Step 4 引导
│   └── hooks/                 # Git Hooks
│       ├── pre-commit         # 提交前检查
│       ├── commit-msg         # 提交消息格式验证
│       └── pre-push           # 推送前检查
└── skills/                      # 代码分析 Skill（可选）
    ├── code-scope/
    │   └── SKILL.md             # 项目扫描、依赖分析、编译测试分析
    └── code-plan/
        ├── SKILL.md             # 迁移规划，生成 requirements.md + design.md
        └── references/          # 语言映射表（C/C++、Java、Python）
```

## 代码分析 Skill（可选）

将 `skills/` 目录复制到你的项目，或安装到全局 `~/.config/opencode/skills/`：

| Skill | 触发条件 | 功能 |
|-------|---------|------|
| `code-scope` | "分析这个项目" / "项目结构是什么" | 扫描项目结构、依赖关系、编译测试分析 |
| `code-plan` | "生成需求文档" / "准备迁移到 Rust" | 消费 code-scope 结果，生成 requirements.md 和 design.md |

**典型用法**：已有 C/C++/Java/Python 项目，想迁移到 Rust：
1. 运行 code-scope 分析源码
2. 运行 code-plan 生成需求和设计文档
3. 用生成的文档进入范式 Step 2 开始编码

## 模板文件清单

| 文件 | 类型 | 说明 |
|------|------|------|
| `step1-requirements.md` | 文档模板 | 需求文档，包含功能需求、非功能需求、约束条件 |
| `step1-design.md` | 文档模板 | 设计文档，包含架构、接口、数据结构、技术选型 |
| `step1-checklist.md` | 检查清单 | 确保需求完整性和设计合理性 |
| `step2-implementation.md` | 检查清单 | Rust 编码规范、代码质量检查项 |
| `step3-testing.md` | 文档模板 | 测试用例记录、测试策略说明 |
| `step3-checklist.md` | 检查清单 | 测试覆盖范围和测试质量检查 |
| `step4-release.md` | 检查清单 | 发布前质量门禁检查 |
| `changelog.md` | 文档模板 | Keep a Changelog 格式 |

## 脚本和 Git Hook（可选扩展）

### 初始化脚本

`scripts/init.sh` 将模板文件和 AGENTS.md 复制到目标 Rust 项目，支持交互式确认避免覆盖已有文件。

### Git Hooks

| Hook | 检查内容 |
|------|----------|
| `pre-commit` | `cargo fmt --check` + `cargo check` |
| `commit-msg` | Conventional Commits 格式验证 |
| `pre-push` | `cargo clippy` + `cargo test` |

安装方式：

```bash
cp scripts/hooks/* .git/hooks/
chmod +x .git/hooks/*
```

## 设计理念

- **AI 引导，人做决策**：AI 提出问题和建议，所有最终决策由开发者确认
- **结构化但不僵化**：每个步骤有明确的模板和检查清单，但可以跳过或调整
- **Rust 原生**：检查项和规范针对 Rust 生态设计（所有权、生命周期、clippy、cargo）
- **轻量级**：纯文档 + 脚本，无额外依赖
