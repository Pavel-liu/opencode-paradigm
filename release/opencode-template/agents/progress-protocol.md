# 进度管理协议

## 概述

`docs/.progress.json` 是跨会话的进度追踪文件，解决 Agent 上下文窗口重置后无法恢复进度的问题。

## Agent 行为规则

### 会话开始时

1. 检查 `docs/.progress.json` 是否存在
2. 如果存在，读取并向用户报告：
   ```
   开发者：检测到上次会话进度：
   - Step 1: 已完成 ✓
   - Step 2: 进行中（已完成 3/7 模块：model, service, config）
   - 下一步: 实现 handler 模块
   是否从上次中断处继续？
   ```
3. 如果不存在，不需要创建（由 Step 1 完成时创建）

### 子任务完成时

每完成一个子任务（如一个模块的编码），立即更新 `docs/.progress.json`：
- 将该任务的 `status` 改为 `"completed"`
- 记录关联的 git commit hash（如有）
- 追加 `session_log` 条目

### 步骤完成时

将对应步骤的 `status` 改为 `"completed"`，记录 `completed_at` 时间戳。

### 绝不执行的操作

- 不要删除已有的进度记录
- 不要回退已完成任务的状态（除非用户明确要求）
- 不要重新实现已标记为 completed 的模块

## JSON Schema

```json
{
  "project": "项目名称",
  "paradigm_version": "2.0",
  "current_step": 1,
  "step1": {
    "status": "pending | in_progress | completed",
    "completed_at": null,
    "artifacts": []
  },
  "step2": {
    "status": "pending | in_progress | completed",
    "completed_at": null,
    "tasks": [
      {
        "id": "M1",
        "module": "src/model.rs",
        "description": "数据模型定义",
        "status": "pending | in_progress | completed",
        "commit": null,
        "blocked_by": null
      }
    ],
    "last_cargo_check": null,
    "last_cargo_clippy": null,
    "checklist_results": []
  },
  "step3": {
    "status": "pending | in_progress | completed",
    "completed_at": null,
    "test_results": {
      "total": 0,
      "passed": 0,
      "failed": 0
    },
    "fr_coverage": {}
  },
  "step4": {
    "status": "pending | in_progress | completed",
    "completed_at": null,
    "version": null,
    "quality_checks": {}
  },
  "session_log": [
    {
      "timestamp": "ISO-8601",
      "action": "描述完成了什么",
      "step": 1
    }
  ]
}
```

## 初始化时机

在 Step 1 生成 `docs/requirements.md` 后，创建 `docs/.progress.json`，填入项目名称和 step1 的初始状态。
