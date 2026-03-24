# AGENTS.md
本文档包含 OpenCode 所需项目信息

---

## 项目目标

设计一套**本地开发人员使用的 AI 与人协作范式**，帮助开发人员更高效地完成需求澄清、软件设计、软件编码、开发者测试、版本发布等工作。

### 目标用户

- 个体开发人员
- 大型开发团队
- 在本地开发环境中使用

### 项目结构（两部分）

**1. AI 协范式（主体）**

4 步协作流程：需求澄清与设计 → 编码实现 → 测试验证 → 交付发布

交付件归档到 `release/` 目录：
- `release/templates/` — 8 个流程模板文件
- `release/scripts/` — 5 个脚本 + 3 个 Git Hook
- `release/opencode-template/` — 范式 AGENTS.md 模板

**2. 代码分析 Skill 集合（辅助工具）**

降低从已有项目迁移到范式的门槛：

| Skill | 职责 |
|-------|------|
| `code-scope` | 项目扫描、编译测试分析、依赖分析、调用链追踪 |
| `code-plan` | 消费 code-scope 输出，与用户交互确认迁移范围，生成 requirements.md + design.md |

安装位置：`~/.config/opencode/skills/`
参考文档：`code-plan/references/`（C/C++、Java、Python 语言映射表 + 输出映射规则）

### 当前状态

**已完成**：
- ✅ 范式脚手架（模板 + AGENTS.md + 脚本 + Git Hook）
- ✅ code-scope Skill（含 Step 2 编译与测试分析）
- ✅ code-plan Skill（合并自 code-migrate + code-require）
- ✅ 所有 Skill 已发布到全局目录和 release/

**待处理**：
- 📋 report.md 评估报告：对范式模板（requirements.md / design.md）的质量评估，建议丰富细节颗粒度和 AI 编码适配性。待重新评估后决定是否实施优化
- 📋 范式 AGENTS.md 模板：report.md 指出 AI-GUIDE 定位单一，可扩展"面向 AI 编码的填写规范"

---

## 交互规范

- 所有回复和思考必须是中文，开头称呼用户为"学智："

## 开发规范

- 开发前先列出对需求的理解，经用户确认后再动手
- 复杂需求拆解成小任务，分步实现
- 添加新功能时不影响原有功能
- 代码变更范围最小化

## Memory 知识图谱（主动读写）

- 每次新对话开始，必须先读取已有记忆
- 发现有价值信息时主动写入

---
