# 流程规则

1. 遵循 4 步流程：需求 → 编码 → 测试 → 发布
2. 每步完成后运行 `bash scripts/verify-checklist.sh <步骤号>` 确认
3. 不要跳步（除非开发者明确要求）
4. 交付件归档到 `release/` 目录
5. 代码变更范围最小化
6. 添加新功能时不影响原有功能

---

## 模板文件参考

| 文件 | 用途 | 使用时机 |
|------|------|----------|
| `templates/step1-requirements.md` | 需求文档模板 | Step 1 开始时 |
| `templates/step1-design.md` | 设计文档模板 | Step 1 需求确认后 |
| `templates/step1-checklist.md` | 需求与设计检查清单 | Step 1 完成时 |
| `templates/step2-implementation.md` | 编码实现检查清单 | Step 2 编码过程中 |
| `templates/step3-testing.md` | 测试文档模板 | Step 3 开始时 |
| `templates/step3-checklist.md` | 测试检查清单 | Step 3 完成时 |
| `templates/step4-release.md` | 发布检查清单 | Step 4 发布前 |
| `templates/changelog.md` | 变更日志模板 | Step 4 生成 CHANGELOG 时 |
| `templates/decisions.md` | 决策日志模板 | 做出设计决策时 |
| `templates/feedback.md` | 范式反馈模板 | 发现改进点时 |

---

## 验证脚本参考

| 脚本 | 用途 | 使用时机 |
|------|------|----------|
| `scripts/verify-checklist.sh <N>` | 可执行检查清单验证 | 每个步骤完成时 |
| `scripts/check-arch.sh` | 架构约束检查 | Step 2 每个模块完成后 |
| `scripts/check-drift.sh <type>` | 漂移检测 | Step 3 / Step 4 |
| `scripts/check-entropy.sh` | 代码熵检测 | Step 4 发布前 |
| `scripts/progress.sh` | 查看进度状态 | 任意时刻 |
