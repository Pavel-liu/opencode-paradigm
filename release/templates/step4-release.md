# Step 4 检查清单：交付发布

> 在发布版本之前，逐项检查。全部通过后方可执行发布。

## 一、版本管理

- [ ] `Cargo.toml` 中 `version` 字段已更新
- [ ] 版本号遵循语义化版本（SemVer）：
  - 主版本号（MAJOR）：不兼容的 API 变更
  - 次版本号（MINOR）：向下兼容的功能新增
  - 修订号（PATCH）：向下兼容的问题修复

## 二、代码质量

- [ ] `cargo fmt --check` 通过（代码格式规范）
- [ ] `cargo check` 通过（编译无错误）
- [ ] `cargo clippy` 无 warning（Lint 检查通过）
- [ ] 所有测试通过（`cargo test`）
- [ ] 无 `TODO` 或 `FIXME` 注释遗留（或已记录为已知问题）
- [ ] 无 `dbg!()` 或 `println!()` 调试代码残留

## 三、文档更新

- [ ] `CHANGELOG.md` 已更新本次变更内容
- [ ] `README.md` 如有需要已更新（新功能说明、安装方式变化等）
- [ ] `cargo doc` 构建无 warning（API 文档完整）
- [ ] 公开 API 的文档注释已更新

## 四、提交历史

- [ ] Git 提交历史整洁（无"修复 typo"之类的琐碎提交，已合并或 rebase）
- [ ] 提交消息遵循 Conventional Commits 格式：
  - `feat: 新功能`
  - `fix: 问题修复`
  - `docs: 文档更新`
  - `refactor: 重构（非新功能、非修复）`
  - `test: 测试相关`
  - `chore: 构建/工具/依赖更新`
- [ ] 无未提交的临时更改（`git status` 干净）

## 五、发布准备

- [ ] 关键交付件已归档到 `release/` 目录
- [ ] 如发布到 crates.io：确认 crate 名称可用，`cargo publish --dry-run` 通过
- [ ] 如打 Git Tag：确认 tag 格式（如 `v1.0.0`）

## 六、发布执行

- [ ] 创建 Git Tag（`git tag v{{版本号}}`）
- [ ] 推送 Tag（`git push origin v{{版本号}}`）
- [ ] 执行发布命令（如 `cargo publish`）
- [ ] 验证发布结果（crates.io 页面 / GitHub Release 页面）

---

<!-- AI-GUIDE
AI 辅助发布时的策略：

1. **自动检查**：依次运行 `cargo fmt --check`、`cargo check`、`cargo clippy`、`cargo test`，报告结果
2. **生成 CHANGELOG**：分析本次 git commit 历史，按 Conventional Commits 分类生成 CHANGELOG 条目
3. **版本号建议**：根据变更类型（feat/fix/breaking change）建议版本号增量
4. **发布前最终确认**：生成发布摘要，包含版本号、变更内容、检查结果，等待人确认
5. **不自动执行发布**：发布命令（tag、push、publish）需人手动确认后执行
-->
