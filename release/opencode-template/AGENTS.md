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

本项目遵循 **4 步协作开发流程**，详细指令按需加载。

```
Step 1              Step 2             Step 3             Step 4
需求澄清与设计  -->  编码实现      -->  测试验证      -->  交付发布
  "想清楚"            "写代码"           "验成果"           "交成果"
```

### 步骤路由

| 触发词 | 加载指令 | 输出 |
|--------|---------|------|
| "开始需求分析" / "新功能" / "我想做一个..." | 读取 `agents/step1-instructions.md` | `docs/requirements.md` + `docs/design.md` |
| "开始编码" / "实现" / "写代码" | 读取 `agents/step2-instructions.md` | 源代码文件 |
| "开始测试" / "测试" / "写测试" | 读取 `agents/step3-instructions.md` | 测试代码 |
| "准备发布" / "发布" / "发版" | 读取 `agents/step4-instructions.md` | CHANGELOG + 版本标签 |

**当触发某个步骤时，先读取对应的指令文件，再按指令执行。**

---

## 会话恢复

- 每次会话开始时，检查 `docs/.progress.json` 是否存在
- 如存在，读取并向用户报告当前进度，从上次中断处继续
- 详见 `agents/progress-protocol.md`

## 决策记忆

- 每次会话开始时，检查 `docs/decisions.md` 是否存在
- 如存在，读取已做决策和已否决方案，不重复提议已否决方案

---

## 参考文件

- 编码规范：`agents/coding-standards.md`
- 流程规则与模板索引：`agents/rules.md`
- 进度管理协议：`agents/progress-protocol.md`
