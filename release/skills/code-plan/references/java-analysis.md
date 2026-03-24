# Java 代码分析参考

## 项目结构识别

### Maven 项目结构

```
project/
├── pom.xml                    # Maven 构建配置
├── src/
│   ├── main/
│   │   ├── java/
│   │   │   └── com/example/
│   │   │       ├── Application.java     # 入口
│   │   │       ├── model/               # 数据模型
│   │   │       │   ├── User.java
│   │   │       │   └── Order.java
│   │   │       ├── service/             # 业务逻辑
│   │   │       │   ├── UserService.java
│   │   │       │   └── OrderService.java
│   │   │       ├── repository/          # 数据访问
│   │   │       │   └── UserRepository.java
│   │   │       ├── controller/          # 接口层
│   │   │       │   └── UserController.java
│   │   │       └── util/                # 工具类
│   │   └── resources/                    # 配置文件
│   │       └── application.properties
│   └── test/
│       └── java/
└── target/                           # 编译输出
```

### Gradle 项目结构

```
project/
├── build.gradle                # Gradle 构建配置
├── settings.gradle             # 项目设置
├── src/main/java/...
└── src/test/java/...
```

### 构建配置解析

**pom.xml** 关键信息：
- `<groupId>` + `<artifactId>` + `<version>` → 项目坐标
- `<dependencies>` → 外部依赖列表
- `<modules>` → 多模块结构
- `<properties>` → 版本号和配置
- `<build><plugins>` → 构建插件

**build.gradle** 关键信息：
- `dependencies { }` → 依赖声明
- `sourceSets { }` → 源码目录
- `subprojects { }` → 子模块

## 模块边界识别

### Java 模块化约定

- **Package** = 模块边界（`com.example.service`）
- **目录结构反映包结构**（每个 package 一个目录）
- **分层架构**常见分层：
  - `controller` / `resource` → HTTP 接口层
  - `service` → 业务逻辑层
  - `repository` / `dao` → 数据访问层
  - `model` / `entity` / `domain` → 数据模型层
  - `util` / `helper` → 工具层
  - `config` / `configuration` → 配置层

### 识别公开 API

- `public` 修饰的 class/interface → 公开类型
- `public` 修饰的方法 → 公开 API
- Spring 注解（`@RestController`, `@Service`, `@Repository`）→ 标识组件类型
- JAX-RS 注解（`@Path`, `@GET`, `@POST`）→ REST API 端点

## AST 查询模式

### 公开 API 提取

```
# 公开方法
public $RET $NAME($$$) { $$$ }

# Spring REST 端点
@GetMapping($$$) / @PostMapping($$$) → 紧跟的方法是 REST API

# JAX-RS 端点
@GET / @POST → 紧跟的方法

# 公开接口方法
public $RET $NAME($$$);
```

### 数据类型提取

```
# class
class $NAME { $$$ }

# interface
interface $NAME { $$$ }

# enum
enum $NAME { $$$ }

# record (Java 16+)
record $NAME($$$) { $$$ }

# 带泛型的类
class $NAME<$GENERIC> { $$$ }

# 注解
@interface $NAME { $$$ }
```

### 注解驱动分析

```
# Spring 框架
@RestController → REST API 控制器
@Service → 业务逻辑服务
@Repository → 数据访问层
@Component → 通用组件
@Autowired / @Inject → 依赖注入点
@Configuration → 配置类
@Entity → JPA 实体
@Table → 数据库表映射
@Column → 字段映射

# Lombok
@Data → 自动生成 getter/setter/toString
@Builder → 构建器模式
@Value → 不可变对象
@AllArgsConstructor → 全参构造
@NoArgsConstructor → 无参构造
```

### 错误处理模式

```
# 受检异常
throws $EXC

# try-catch
try { $$$ } catch ($EXC $VAR) { $$$ } finally { $$$ }

# 自定义异常
class $NAME extends Exception { $$$ }

# Optional
Optional<$T>
.orElse($$$)
.orElseThrow($$$)
```

## Java → Rust 常见映射

| Java 模式 | Rust 等价 | 注意事项 |
|----------|----------|---------|
| `class Foo` | `struct Foo { ... } impl Foo { ... }` | 数据和行为分离 |
| `interface Foo` | `trait Foo` | 接口→trait |
| `class Foo implements Bar` | `impl Bar for Foo` | 实现接口→实现 trait |
| `class Foo extends Bar` | `struct Foo { bar: Bar }` 或 `impl Bar for Foo` | 继承→组合或 trait |
| `abstract class` | `trait` + 默认实现 | 抽象类→trait |
| `enum Foo { A, B }` | `enum Foo { A, B }` | 直接对应 |
| `enum Foo { A(String), B(int) }` | `enum Foo { A(String), B(i32) }` | Java 无此特性，Rust 原生支持 |
| `String` | `String` / `&str` | 注意 Java String 是 UTF-16 |
| `List<T>` | `Vec<T>` | 动态数组 |
| `Map<K,V>` | `HashMap<K,V>` | 哈希映射 |
| `Set<T>` | `HashSet<T>` | 哈希集合 |
| `Optional<T>` | `Option<T>` | 直接对应 |
| `null` | `None` / `Option<T>` | 消除 null |
| `try/catch` | `Result<T,E>` + `?` | 异常→错误传播 |
| `throws Exception` | `fn foo() -> Result<T, E>` | 方法签名中的错误 |
| `final` | `const` / 不可变引用 | Rust 默认不可变 |
| `static final` | `const` / `lazy_static!` | 类常量 |
| `synchronized` | `Mutex<T>` / `RwLock<T>` | 同步原语 |
| `Runnable` / `Callable` | `FnOnce()` / `FnMut()` | 闭包 trait |
| `@Override` | 自动检查（trait impl） | Rust 编译器自动检查 |
| `@Data` (Lombok) | `#[derive(Debug, Clone, PartialEq)]` | derive 宏 |
| `@Builder` (Lombok) | `Builder` 模式或手动实现 | 无直接对应 |
| `@Autowired` | 构造函数注入 | 手动传递依赖 |
| `Stream<T>` | `Iterator` + 适配器方法 | 惰性求值类似 |
| `Generic<T>` | `T`（泛型参数） | 泛型语法不同 |
| `new Foo()` | `Foo::new()` / `Foo { ... }` | 构造方式不同 |
| `this` | `&self` / `&mut self` | 显式 self 参数 |
| `super.method()` | `Trait::method(self)` | trait 方法调用 |
| `instanceof` | `match` + 模式匹配 | 更强大的模式匹配 |
| `getter/setter` | 直接字段访问或 `getter()` 方法 | Rust 惯用直接访问 |

## OOP → Rust 架构转换策略

### 继承层次 → Trait 组合

```java
// Java: 继承层次
class Animal { void speak(); }
class Dog extends Animal { void speak() { "woof" } }
class Cat extends Animal { void speak() { "meow" } }
```

```rust
// Rust: trait + 组合
trait Animal {
    fn speak(&self) -> &str;
}
struct Dog;
impl Animal for Dog {
    fn speak(&self) -> &str { "woof" }
}
struct Cat;
impl Animal for Cat {
    fn speak(&self) -> &str { "meow" }
}
```

### Singleton → 模块级静态实例

```java
// Java
class Database {
    private static Database instance;
    public static Database getInstance() { ... }
}
```

```rust
// Rust: 模块直接提供
mod database {
    pub fn query(&self, sql: &str) -> Result<...> {
        // 直接实现，或用 lazy_static / once_cell
    }
}
```

## 技术选型建议

| Java 外部库 | 推荐的 Rust crate | 理由 |
|-----------|------------------|------|
| Spring Boot | axum / actix-web | 高性能 HTTP 框架 |
| Spring Data / JPA | sqlx / diesel | 数据库 ORM |
| Jackson / Gson | serde + serde_json | 序列化标准 |
| SLF4J / Logback | tracing + tracing-subscriber | 结构化日志 |
| JUnit | 内置 `#[test]` / criterion | 测试框架 |
| Mockito | mockall | Mock 框架 |
| Apache HttpClient | reqwest | HTTP 客户端 |
| Lombok | derive 宏 (手动) | Rust 无需 Lombok |
| Guava | 标准库 + itertools | 大部分功能已内置 |
| OkHttp | reqwest | HTTP 客户端 |
| Retrofit | reqwest + 手动封装 | 或 tower + hyper |
