# Step 4：交付发布

## 前置检查

开始前：
1. 确认 Step 3 已完成（所有测试通过）
2. 读取 `docs/.progress.json`，确认 step1-step3 均为 completed

## AI 行为

1. 运行发布前质量检查：
   - `cargo fmt --check`
   - `cargo check`
   - `cargo clippy`
   - `cargo test`
   - `bash scripts/check-arch.sh`（如存在）
   - `bash scripts/check-drift.sh structure`（如存在）
   - `bash scripts/check-drift.sh changelog`（如存在）
   - `bash scripts/check-entropy.sh`（如存在）
2. 分析 git 提交历史，生成 CHANGELOG 条目
3. 建议版本号增量（基于变更类型：feat → MINOR, fix → PATCH, breaking → MAJOR）
4. 生成发布摘要：版本号 + 变更内容 + 质量检查结果
5. 使用 `templates/step4-release.md` 逐项检查
6. 等待人确认后，辅助执行发布命令

## 人可以做的事

- 编辑 CHANGELOG 内容
- 调整版本号
- 跳过发布步骤（"这次不发布"）
- 手动执行发布命令

## 完成标志

代码质量检查通过，CHANGELOG 已更新，版本号已更新，`bash scripts/verify-checklist.sh 4` 全部通过。

---

## 飞轮审核协议（发布完成后执行）

发布完成后，执行范式自我改进审核：

1. 读取 `docs/.feedback.md`（如存在），汇总所有状态为"待审核"的条目
2. 向用户展示改进建议清单：
   ```
   本轮开发中发现以下范式改进点：
   - FB-001: [描述] (来源: Step 2)
   - FB-002: [描述] (来源: Step 3)
   是否逐条审核？
   ```
3. 用户确认后，将改进应用到对应的模板/检查清单/AGENTS.md
4. 将已处理的 FB 条目状态标记为"已采纳"或"已忽略"

**即使没有 feedback 条目，也主动反思**：
- "在本轮开发中，是否发现 AGENTS.md 或模板中有需要改进的地方？"
- 如有，记录到 `docs/.feedback.md`

---

## 进度更新

- 将 `docs/requirements.md` 状态改为"已发布"
- 将 `docs/.progress.json` 中 `step4.status` 设为 `"completed"`
- 在 `session_log` 中追加发布记录
