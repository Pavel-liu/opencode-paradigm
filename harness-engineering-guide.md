# Harness Engineering 详细资料

> 如果 2025 年是 AI Agent 证明自己能写代码的一年，那么 2026 年就是业界认识到 **Agent 不是难点——Harness 才是** 的一年。

---

## 一、什么是 Harness Engineering

### 1.1 定义

**Harness Engineering（驾具工程）** 是一门新兴的工程学科，专注于设计围绕 AI Agent 的**环境、约束和反馈循环系统**，使 Agent 能够可靠、大规模地生产软件。

核心公式：**Agent = Model + Harness**

- **Model** 提供智能（推理、生成能力）
- **Harness** 使智能变得可用（约束、工具、反馈、工作流）

类比：如果 LLM 是 CPU，那么 Harness 就是操作系统。

> 来源：[LangChain - The Anatomy of an Agent Harness](https://blog.langchain.com/the-anatomy-of-an-agent-harness/)

### 1.2 术语溯源

"Harness" 一词源自马具——缰绳、马鞍、嚼子——用于引导强大但不可预测的动物朝正确方向前进。隐喻是刻意的：

| 隐喻 | 对应 |
|------|------|
| 马 | AI 模型 |
| 马具（缰绳、围栏） | 基础设施——约束、护栏、反馈循环 |
| 骑手 | 人类工程师 |

该术语由 Mitchell Hashimoto（HashiCorp 联合创始人）在 2026 年 2 月正式提出：

> "每当你发现 Agent 犯了一个错误，你就花时间工程化一个解决方案，使 Agent **永远不会再犯同样的错误**。"

> 来源：[Martin Fowler - Harness Engineering](https://martinfowler.com/articles/exploring-gen-ai/harness-engineering.html)

### 1.3 起源实证：OpenAI Codex 实验

2025 年 8 月起，OpenAI 一个 3-7 人的工程团队进行了为期 5 个月的实验：

- **100 万行代码**，零行由人类手写
- 合并约 **1500 个 Pull Request**
- 开发速度比手动开发快约 **10 倍**

工程师的工作不是写代码，而是设计让 AI 能可靠写代码的**系统**——这个系统就是 Harness。

> 来源：[OpenAI - Harness engineering: leveraging Codex in an agent-first world](https://openai.com/index/harness-engineering/)

---

## 二、三个时代的演进：Prompt → Context → Harness

### 2.1 演进时间线

| 时代 | 时间 | 核心问题 | 优化对象 | 人类角色 |
|------|------|----------|----------|----------|
| **Prompt Engineering** | 2023-2024 | 我该怎么问？ | 指令本身 | 作者 |
| **Context Engineering** | 2025 年中 | 模型该看到什么？ | 输入上下文窗口 | 架构师 |
| **Harness Engineering** | 2026 年 2 月 | 整个系统该怎么设计？ | 模型周围的环境 | 系统设计师 |

### 2.2 三者的关系：嵌套递进

```
┌─────────────────────────────────────────────┐
│  Harness Engineering                        │
│  (环境设计、约束、反馈循环、生命周期管理)       │
│  ┌─────────────────────────────────────┐    │
│  │  Context Engineering                │    │
│  │  (RAG、压缩、结构化笔记、工具结果)    │    │
│  │  ┌─────────────────────────────┐    │    │
│  │  │  Prompt Engineering         │    │    │
│  │  │  (系统提示、指令、示例)       │    │    │
│  │  └─────────────────────────────┘    │    │
│  └─────────────────────────────────────┘    │
└─────────────────────────────────────────────┘
```

**类比**：盖房子时——
- Prompt Engineering = 学会怎么跟电工说话
- Context Engineering = 把图纸给电工看
- Harness Engineering = 设计整个工地，让电工、水管工、木工能同时工作而不互相干扰

每个时代没有取代前一个，而是**累积叠加**。

> 来源：[From Prompt Engineering to Harness Engineering: The Three Eras](https://softmaxdata.com/blog/from-prompt-engineering-to-harness-engineering-the-three-eras-of-building-with-ai/)

### 2.3 核心区别

| | Prompt Eng. | Context Eng. | Harness Eng. |
|---|---|---|---|
| **工作单元** | 单次提示/响应 | 多轮会话 | 整个自主功能开发 |
| **解决的问题** | 输出质量差 | 信息不足/遗忘 | 架构漂移、质量退化、并行冲突 |
| **失败模式** | 一次性输出错误 | 上下文不足导致偏差 | 数周内渐进式退化 |

> 来源：[Harness Engineering Is Not Context Engineering](https://mtrajan.substack.com/p/harness-engineering-is-not-context)

---

## 三、Harness 的核心组成

Martin Fowler 将 Harness 归纳为 **三大核心类别**，SmartScope 进一步扩展为 **四象限模型**：

### 3.1 三大核心（Martin Fowler 框架）

#### (1) Context Engineering（上下文工程）

**解决的问题**：Agent 该看到什么信息？

- 不仅是编写 prompt，而是管理 Agent 在每一步看到的**完整信息管道**
- 包括：系统提示、检索文档、对话历史、工具执行结果、环境状态

**关键教训**——巨型 AGENTS.md 的失败：

OpenAI 最初尝试将所有指令放入一个巨大的 AGENTS.md 文件。结果可预见地失败了——**上下文窗口是稀缺资源**。巨大的指令文件挤占了任务本身、代码和相关文档的空间，导致 Agent 要么遗漏关键约束，要么开始优化错误的目标。

> "当所有东西都被描述为重要时，Agent 倾向于停止遵守规则，退化为粗糙的模式匹配。"

**最佳实践**：用小型 AGENTS.md 指向更深层的信息源（设计文档、架构图、执行计划、质量标准），全部纳入版本控制。

**上下文腐烂（Context Rot）问题**：
模型有"注意力预算"。塞入上下文窗口的每个 token 都在争夺模型的注意力。2025 年的研究发现，当相关信息嵌入较长上下文时，LLM 准确率**下降 24.2%**。

> 来源：[NxCode - Harness Engineering Complete Guide](https://www.nxcode.io/resources/news/harness-engineering-complete-guide-ai-agent-codex-2026)

#### (2) Architectural Constraints（架构约束）

**解决的问题**：如何**机械性地**阻止偏差？

在文档中写规则，Agent 仍然可以违反。在系统层面强制执行，则从根本上防止违规。

**OpenAI 的实践**：

依赖方向被机械性强制执行：
```
Types → Config → Repo → Service → Runtime → UI
```

- 使用**自定义 Linter**（由 Codex 自己生成！）和结构性测试
- 当 Linter 失败时，错误消息被设计为**将修正指令直接注入 Agent 的上下文**
- 违反依赖方向的代码被 Linter 阻止，并立即激活反馈循环让 Agent 自行修复

**"品味不变量"（Taste Invariants）**——超越编译检查的质量标准：
- 结构化日志的静态强制
- 命名规范检查
- 文件大小限制
- 平台特定的可靠性要求

> "通过强制不变量而非微管理实现，让 Agent 快速交付而不损害基础。"

> 来源：[OpenAI - Harness engineering](https://openai.com/index/harness-engineering/), [InfoQ - OpenAI Introduces Harness Engineering](https://www.infoq.com/news/2026/02/openai-harness-engineering-codex/)

#### (3) Garbage Collection（垃圾回收 / 熵管理）

**解决的问题**：如何应对长期质量退化？

Agent 会复制代码库中已有的模式——包括不好的模式。时间一长，必然导致**漂移（drift）**。

**OpenAI 的经历**：
- 团队曾经每周五花一整天清理"AI 垃圾"（约 20% 的工作时间），无法扩展
- 解决方案：运行**后台 Agent** 持续扫描代码和文档中的偏差，并自动创建重构 PR

**最佳实践**：
- 将"黄金原则"直接编码到代码库中
- 自动化代码垃圾回收是 Harness 设计的一部分
- 在实施阶段 61-90 天时，引入周期性扫描任务来修复模式漂移

> 来源：[Martin Fowler - Harness Engineering](https://martinfowler.com/articles/exploring-gen-ai/harness-engineering.html)

### 3.2 四象限模型（SmartScope 扩展）

| 象限 | 核心问题 | 内容 |
|------|----------|------|
| **架构约束** | 防止什么？ | Linter、依赖规则、结构性测试 |
| **反馈循环** | 测量什么？ | CI/CD 验证、可观测性、测试结果 |
| **工作流控制** | 如何运行？ | 任务拆分、并行执行、权限管理 |
| **改进循环** | 如何维持？ | 熵管理、文档新鲜度、自我改进 |

> 来源：[SmartScope - What Is Harness Engineering](https://smartscope.blog/en/blog/harness-engineering-overview/)

---

## 四、"On the Loop" 概念（Martin Fowler / Thoughtworks）

### 4.1 In the Loop vs. On the Loop

Martin Fowler 和 Thoughtworks 提出了一个关键概念转变：

| 模式 | 含义 | 人类做什么 |
|------|------|-----------|
| **In the Loop** | 人在循环内 | 亲自检查 Agent 的每个产出 |
| **On the Loop** | 人在循环上 | 改进产生产出的 Harness 系统本身 |

> "当你对 Agent 的产出不满意时，'on the loop' 的做法不是修改产出本身，而是修改**产生该产出的 Harness**，使其产出我们想要的结果。"

### 4.2 飞轮效应（Self-Improving Harness）

Fowler 描述了一个自我改进的飞轮：

```
构建 Harness → Agent 执行 → 评估结果
     ↑                              │
     └──── Agent 推荐改进 Harness ←──┘
```

- 给 Agent 评估循环性能所需的信息
- 起点是 Harness 中已有的测试和评估
- 随着添加更丰富的信号（流水线阶段、失败场景验证、生产运营数据），飞轮变得更强大
- 最终：Agent Harness 能**生成改进自身的建议**

### 4.3 未来展望

> "Harness Engineering 和 humans on the loop 会有帮助，但未知因素将不可避免地提升**可观测性**的重要性。我们可能会看到一个未来，开发者的大部分精力花在弄清楚系统认为自己在做什么，可观测性工具变成新的 IDE。"

> 来源：[Martin Fowler - Humans and Agents in Software Engineering Loops](https://martinfowler.com/articles/exploring-gen-ai/humans-and-agents.html)

---

## 五、Anthropic 的长时运行 Agent Harness

### 5.1 核心挑战

随着 AI Agent 承担更复杂的任务（跨越数小时甚至数天），核心挑战是：Agent 必须在**离散会话**中工作，每个新会话开始时**没有之前的记忆**。上下文窗口有限，大多数复杂项目无法在单个窗口内完成。

### 5.2 双重解决方案

Anthropic 开发了一个两层结构：

#### (1) Initializer Agent（初始化 Agent）

在首次运行时设置环境，创建未来 Coding Agent 需要的所有上下文：

- **`init.sh`**：定义如何启动开发服务器和运行应用
- **`claude-progress.txt`**：跨会话的进度日志
- **初始 git commit**：建立版本控制基线
- **功能列表文件（JSON 格式）**：将用户的高层提示扩展为**数百个具体的、可测试的需求**（初始标记为 "failing"，让后续 Agent 清楚知道完整功能范围）

#### (2) Coding Agent（编码 Agent）

增量式工作：每个会话实现一个功能 → 运行端到端测试 → 提交干净代码 → 更新进度。

这种工程化的工作流防止 Agent"一次性完成"任务或过早标记项目为完成。

### 5.3 关键洞察

| 洞察 | 说明 |
|------|------|
| **文件 + Git 追踪进度** | 让 Agent 在新的上下文窗口开始时快速理解工作状态 |
| **结构化制品 > 原始上下文** | 用持久化的 JSON 功能列表、Git 历史、进度文件替代上下文压缩 |
| **显式行为约束** | "删除或编辑测试是不可接受的"——模型不会自然表现出增量开发或全面测试行为 |
| **测试工具很重要** | 添加测试工具显著提升了 Agent 识别和修复 Bug 的能力 |

### 5.4 实证案例：用 16 个 Agent 写 C 编译器

Anthropic 发表了一个配套案例：用 16 个 Agent 从零开始编写基于 Rust 的 C 编译器，能编译 Linux 内核：

- **近 2000 个 Claude Code 会话**
- **$20,000 API 成本**
- **10 万行编译器代码**
- 可以在 x86、ARM、RISC-V 上构建 Linux 6.9

> 关键收获：大部分精力花在**设计围绕 Claude 的环境**——测试、环境、反馈——使其能在无人干预的情况下自我定位。

> 来源：[Anthropic - Effective harnesses for long-running agents](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents), [Anthropic - Building C Compiler](https://www.anthropic.com/engineering/building-c-compiler)

---

## 六、AGENTS.md 最佳实践

### 6.1 AGENTS.md 的角色

AGENTS.md 是 Agent 启动时读取的项目指令文件，是 Harness 的核心组件之一。它定义了 Agent 的"世界观"——项目结构、编码规则、命名规范、工作流程。

### 6.2 发现与优先级（OpenAI Codex）

Codex 在启动时构建指令链：

```
全局 ~/.codex/AGENTS.override.md (最高优先级)
  └→ ~/.codex/AGENTS.md
     └→ 项目 Git 根目录/AGENTS.override.md
        └→ 项目 Git 根目录/AGENTS.md
           └→ ...逐级向下到当前工作目录
```

### 6.3 核心原则

| 原则 | 说明 |
|------|------|
| **精简** | HumanLayer 的 CLAUDE.md 不到 60 行 |
| **指向而非堆砌** | 小型 AGENTS.md 指向深层信息源 |
| **机器可读** | 为 Agent 的可解析性优化，而非人类阅读体验 |
| **版本化** | 与代码一起纳入版本控制 |
| **可操作** | 包含 Agent 可以执行的命令（测试、Lint） |

### 6.4 反模式

- **巨型指令文件**：所有东西标为"重要"，结果什么都不重要
- **纯文档描述**：写在文档中的规则 Agent 仍可违反，需要在系统层面强制执行
- **一次性编写**：AGENTS.md 应该是活文档，持续迭代

> 来源：[OpenAI - Custom instructions with AGENTS.md](https://developers.openai.com/codex/guides/agents-md), [HumanLayer - Skill Issue: Harness Engineering](https://www.humanlayer.dev/blog/skill-issue-harness-engineering-for-coding-agents)

---

## 七、实践中的 Harness 工程清单

### 7.1 Harness 四大功能

一个有效的 Harness 需要实现四个功能：

| 功能 | 描述 | 实现方式 |
|------|------|---------|
| **Constrain（约束）** | 限制 Agent 能做什么 | 架构边界、依赖规则、权限系统 |
| **Inform（告知）** | 告诉 Agent 该做什么 | 上下文工程、文档、AGENTS.md |
| **Verify（验证）** | 确认 Agent 做对了 | 测试、Lint、CI 验证 |
| **Correct（纠正）** | Agent 做错时修正 | 反馈循环、自修复机制 |

### 7.2 实际构建步骤

**第一阶段：基础（1-30 天）**
1. 编写精简的 AGENTS.md / CLAUDE.md
2. 设置 CI/CD 管道（测试 + Lint）
3. 定义架构依赖方向
4. 建立 Conventional Commits 规范

**第二阶段：强化（31-60 天）**
5. 实现自定义 Linter（错误消息包含修正指令）
6. 建立 Agent 自审循环
7. 设置结构性测试
8. 文档作为"信息源"纳入版本控制

**第三阶段：自动化（61-90 天）**
9. 引入后台 Garbage Collection Agent
10. 建立自我改进飞轮
11. 添加可观测性信号
12. 持续优化 Harness

### 7.3 关键度量

| 指标 | 说明 |
|------|------|
| Agent 任务成功率 | 代码通过 CI 的比例 |
| 反馈循环延迟 | 从错误发生到 Agent 收到修正的时间 |
| 模式漂移速率 | 代码偏离架构约束的频率 |
| 人类干预频率 | 需要人工介入的比例（越低越好） |
| Token 效率 | 每完成任务消耗的 token 数 |

---

## 八、Harness Engineering 的实证影响

### 8.1 性能差异

> "仅改变 Harness（不换模型），LangChain 的 coding agent 在 Terminal Bench 2.0 上从 Top 30 跃升到 Top 5。"

> "在一个实验中，仅改变编辑界面就让一个模型的得分从 6.7% 提升到 68.3%。"

### 8.2 核心洞察

> **"模型是商品化的——Claude、GPT-4、Gemini 表现相似。Harness 决定了 Agent 是成功还是失败。"**

> 来源：[LangChain - Improving Deep Agents with Harness Engineering](https://blog.langchain.com/improving-deep-agents-with-harness-engineering/)

---

## 九、与本项目（opencode-paradigm）的关系

本项目的 `release/` 目录实际上就是一个 **Harness Engineering 的实践**：

| Harness 组件 | 本项目对应 |
|-------------|-----------|
| **AGENTS.md** | `opencode-template/AGENTS.md`（总流程定义） |
| **Context Engineering** | `templates/*.md`（结构化模板引导 Agent 获取正确信息） |
| **Architectural Constraints** | Step 2 编码检查清单（Rust 所有权、生命周期、unsafe 检查） |
| **Feedback Loops** | `cargo check` + `cargo clippy` + `cargo test` 循环 |
| **Garbage Collection** | Step 4 发布前质量门禁 + 文档状态管理 |
| **Workflow Control** | 4 步流程（需求→编码→测试→发布）+ 触发词 |
| **Skills（工具能力）** | `code-scope` + `code-plan`（代码分析与迁移规划） |

本项目是 Harness Engineering 理念在 **Rust 开发 + 中文环境** 下的具体落地。

---

## 十、关键参考资源

### 奠基性文章
- [OpenAI - Harness engineering: leveraging Codex in an agent-first world](https://openai.com/index/harness-engineering/)
- [Martin Fowler - Harness Engineering](https://martinfowler.com/articles/exploring-gen-ai/harness-engineering.html)
- [Martin Fowler - Humans and Agents in Software Engineering Loops](https://martinfowler.com/articles/exploring-gen-ai/humans-and-agents.html)
- [Anthropic - Effective harnesses for long-running agents](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)

### 深度技术
- [arXiv - Building AI Coding Agents for the Terminal: Scaffolding, Harness, Context Engineering](https://arxiv.org/abs/2603.05344)
- [LangChain - The Anatomy of an Agent Harness](https://blog.langchain.com/the-anatomy-of-an-agent-harness/)
- [LangChain - Improving Deep Agents with Harness Engineering](https://blog.langchain.com/improving-deep-agents-with-harness-engineering/)
- [OpenAI - Unlocking the Codex harness: how we built the App Server](https://openai.com/index/unlocking-the-codex-harness/)
- [OpenAI - Unrolling the Codex agent loop](https://openai.com/index/unrolling-the-codex-agent-loop/)

### 实践指南
- [OpenAI - Custom instructions with AGENTS.md](https://developers.openai.com/codex/guides/agents-md)
- [OpenAI - Building an AI-Native Engineering Team](https://developers.openai.com/codex/guides/build-ai-native-engineering-team)
- [NxCode - Harness Engineering: The Complete Guide (2026)](https://www.nxcode.io/resources/news/harness-engineering-complete-guide-ai-agent-codex-2026)
- [HumanLayer - Skill Issue: Harness Engineering for Coding Agents](https://www.humanlayer.dev/blog/skill-issue-harness-engineering-for-coding-agents)

### 概念辨析
- [SmartScope - What Is Harness Engineering: Defining the 'Outside' of Context Engineering](https://smartscope.blog/en/blog/harness-engineering-overview/)
- [Harness Engineering Is Not Context Engineering](https://mtrajan.substack.com/p/harness-engineering-is-not-context)
- [From Prompt Engineering to Harness Engineering: The Three Eras](https://softmaxdata.com/blog/from-prompt-engineering-to-harness-engineering-the-three-eras-of-building-with-ai/)
- [Parallel.ai - What is an agent harness?](https://parallel.ai/articles/what-is-an-agent-harness)

### 行业分析
- [InfoQ - OpenAI Introduces Harness Engineering](https://www.infoq.com/news/2026/02/openai-harness-engineering-codex/)
- [2025 Was Agents. 2026 Is Agent Harnesses.](https://aakashgupta.medium.com/2025-was-agents-2026-is-agent-harnesses-heres-why-that-changes-everything-073e9877655e)
- [The Rise of AI Harness Engineering](https://cobusgreyling.substack.com/p/the-rise-of-ai-harness-engineering)
- [Anthropic - Building C Compiler](https://www.anthropic.com/engineering/building-c-compiler)
