# 更新日志

本项目的所有重要变更都记录在此文件中。

格式基于 [Keep a Changelog](https://keepachangelog.com/zh-CN/)
版本管理遵循 [语义化版本](https://semver.org/lang/zh-CN/)

## [未发布]

### 新增 (Added)
- `{{示例：新增用户注册和登录功能}}`
- `{{示例：新增 JWT 认证中间件}}`

### 变更 (Changed)
- `{{示例：重构数据库连接池，改用 r2d2}}`

### 废弃 (Deprecated)
- `{{示例：`old_login()` 将在下个版本移除，请使用 `login()`}}`

### 移除 (Removed)

### 修复 (Fixed)
- `{{示例：修复并发注册时的竞态条件}}`
- `{{示例：修复 JWT 令牌过期时间计算错误}}`

### 安全 (Security)
- `{{示例：升级 bcrypt cost factor 到 12}}`

---

<!-- AI-GUIDE
AI 生成 CHANGELOG 条目时的策略：

1. **基于 git log**：分析 `git log` 中的提交消息，按 Conventional Commits 前缀分类
2. **归类准确**：
   - `feat:` → 新增 (Added)
   - `fix:` → 修复 (Fixed)
   - `refactor:` → 变更 (Changed)
   - `docs:` → 可合并到变更中
   - `perf:` → 变更 (Changed)
   - `BREAKING CHANGE:` → 移除 (Removed) + 在变更中说明
3. **用户友好的描述**：将技术性的提交消息翻译为用户可理解的变更说明
4. **保持简洁**：每条变更一行，不需要解释实现细节
5. **不要遗漏**：每个提交都应有对应的 CHANGELOG 条目（除 merge commit 和 chore 外）
-->
