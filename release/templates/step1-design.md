# 设计文档

> 填写说明：将 `{{占位符}}` 替换为实际内容。设计应覆盖所有功能需求，每个设计决策需说明理由。

## 设计概述

`{{一句话总结设计方案。例如：基于 JWT 的无状态认证系统，使用 axum 中间件实现请求拦截。}}`

## 架构设计

### 模块划分

```
{{项目根目录}}/
├── src/
│   ├── main.rs              # 入口，启动 HTTP 服务
│   ├── config.rs            # 配置加载（环境变量、配置文件）
│   ├── auth/                # 认证模块
│   │   ├── mod.rs
│   │   ├── handler.rs       # HTTP handler（注册、登录、刷新）
│   │   ├── service.rs       # 业务逻辑（密码验证、令牌生成）
│   │   ├── repository.rs    # 数据库操作（用户 CRUD）
│   │   ├── middleware.rs     # JWT 认证中间件
│   │   └── model.rs         # 数据模型（User、Claims）
│   ├── db.rs                # 数据库连接池
│   └── error.rs             # 统一错误类型
```

### 模块依赖关系

```
main.rs → auth/handler.rs → auth/service.rs → auth/repository.rs
                                     ↓
                              config.rs（获取密钥配置）
                                     ↓
                              db.rs（数据库连接）

auth/middleware.rs → auth/model.rs（令牌解析与验证）
auth/handler.rs → error.rs（统一错误响应）
```

## 接口设计

### 公开 API

#### 注册接口

```rust
/// 用户注册
///
/// 接收邮箱和密码，创建用户记录，返回 JWT 令牌对。
pub async fn register(
    State(state): State<AppState>,
    Json(req): Json<RegisterRequest>,
) -> Result<Json<TokenPair>, AppError>
```

**请求体**：

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| email | String | 是 | 邮箱地址，需符合 RFC 5322 格式 |
| password | String | 是 | 密码，最少 8 位，含大小写和数字 |

**响应体**：

| 字段 | 类型 | 说明 |
|------|------|------|
| access_token | String | JWT 访问令牌，有效期 24h |
| refresh_token | String | 刷新令牌，有效期 7d |

#### 登录接口

```rust
/// 用户登录
///
/// 验证邮箱和密码，返回 JWT 令牌对。
pub async fn login(
    State(state): State<AppState>,
    Json(req): Json<LoginRequest>,
) -> Result<Json<TokenPair>, AppError>
```

### 核心数据结构

```rust
/// 用户模型
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct User {
    pub id: Uuid,
    pub email: String,
    pub password_hash: String,
    pub created_at: DateTime<Utc>,
    pub updated_at: DateTime<Utc>,
}

/// JWT Claims
#[derive(Debug, Serialize, Deserialize)]
pub struct Claims {
    pub sub: Uuid,        // 用户 ID
    pub email: String,
    pub exp: usize,        // 过期时间
    pub iat: usize,        // 签发时间
}

/// 统一错误类型
#[derive(Debug, thiserror::Error)]
pub enum AppError {
    #[error("认证失败：{0}")]
    Unauthorized(String),

    #[error("参数错误：{0}")]
    BadRequest(String),

    #[error("用户已存在")]
    Conflict,

    #[error("内部错误")]
    Internal(#[from] sqlx::Error),
}
```

## 技术选型

| 技术点 | 选择 | 理由 | 替代方案 |
|--------|------|------|----------|
| HTTP 框架 | axum | 性能优秀，与 tokio 生态无缝集成 | actix-web（性能略好但 API 风格不同） |
| 数据库驱动 | sqlx | 编译期 SQL 检查，异步原生支持 | diesel（需宏，异步支持有限） |
| 密码哈希 | bcrypt | 业界标准，内置 salt | argon2（更安全但性能略低） |
| JWT 库 | jsonwebtoken | 成熟稳定，社区活跃 | jwt-authority（更轻量） |
| 错误处理 | thiserror | 零成本抽象，自动实现 Error trait | anyhow（不适合库/公开 API） |

## 文件结构规划

| 路径 | 用途 | 状态 |
|------|------|------|
| `src/main.rs` | 入口，初始化并启动服务 | 修改 |
| `src/config.rs` | 配置加载 | 新增 |
| `src/auth/mod.rs` | 认证模块入口 | 新增 |
| `src/auth/handler.rs` | HTTP handler | 新增 |
| `src/auth/service.rs` | 业务逻辑 | 新增 |
| `src/auth/repository.rs` | 数据库操作 | 新增 |
| `src/auth/middleware.rs` | JWT 中间件 | 新增 |
| `src/auth/model.rs` | 数据模型 | 新增 |
| `src/db.rs` | 数据库连接池 | 新增 |
| `src/error.rs` | 错误类型 | 新增 |
| `migrations/001_create_users.sql` | 用户表 DDL | 新增 |

## 数据流

```
请求 → axum Router → 认证中间件（可选，仅保护路由）
                       ↓
                   Handler 层（参数校验）
                       ↓
                   Service 层（业务逻辑）
                       ↓
                   Repository 层（数据库操作）
                       ↓
                   返回 Result<T, AppError>
                       ↓
                   统一错误响应格式 { "error": "...", "code": 400 }
```

## 错误处理策略

- **Handler 层**：负责参数校验和类型转换，返回 `Result<Json<T>, AppError>`
- **Service 层**：负责业务规则校验，返回 `Result<T, AppError>`
- **Repository 层**：负责数据库操作，将 `sqlx::Error` 转换为 `AppError`
- **全局错误处理**：通过 axum 的 `IntoResponse` 为 `AppError` 实现统一 JSON 响应

## 风险评估

| 风险描述 | 影响 | 缓解措施 | 优先级 |
|----------|------|----------|--------|
| `{{JWT 密钥泄露}}` | `{{所有用户认证失效}}` | `{{使用环境变量存储密钥，定期轮换，支持密钥热更新}}` | 高 |
| `{{密码哈希算法被破解}}` | `{{用户密码泄露}}` | `{{使用 bcrypt cost >= 12，可平滑迁移到 argon2}}` | 低 |
| `{{数据库连接池耗尽}}` | `{{服务不可用}}` | `{{设置合理的最大连接数，添加连接超时}}` | 中 |

---

<!-- AI-GUIDE
引导开发者完成设计文档时，AI 应遵循以下策略：

1. **先确认需求**：确保需求文档已确认后再开始设计，避免设计脱离需求
2. **架构从简到繁**：先画最简单的架构，问"这样能满足需求吗？"，逐步扩展
3. **每个决策要问"为什么"**：当开发者选择某个技术方案时，追问理由，确认不是随意的
4. **接口设计要完整**：不只定义正常路径，还要讨论错误情况（参数缺失、权限不足等）
5. **错误处理前置**：在设计阶段就确定错误处理策略，不要留到编码时再想
6. **文件结构要实际**：基于项目当前结构规划，不要画饼式设计
7. **风险识别要诚实**：主动指出可能的陷阱，比如并发问题、性能瓶颈
-->
