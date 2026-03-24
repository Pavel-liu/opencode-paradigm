# C/C++ 代码分析参考

## 项目结构识别

### 常见 C 项目结构

```
project/
├── CMakeLists.txt          # CMake 构建配置
├── Makefile                # Make 构建配置
├── include/                # 头文件（公开接口）
│   ├── project/
│   │   ├── module_a.h      # 模块 A 的公开头文件
│   │   └── module_b.h
├── src/                    # 源文件（实现）
│   ├── module_a.c
│   ├── module_b.c
│   └── main.c              # 入口
├── tests/                  # 测试
└── third_party/            # 第三方依赖
```

### 常见 C++ 项目结构

```
project/
├── CMakeLists.txt
├── include/                # 头文件
├── src/                    # 源文件
├── lib/                    # 库代码
├── tests/                  # 测试
└── examples/               # 示例
```

### 构建配置解析

**CMakeLists.txt** 关键信息：
- `project(NAME VERSION ...)` → 项目名称和版本
- `find_package(PKG)` → 外部依赖
- `add_library(name ...)` → 库模块
- `add_executable(name ...)` → 可执行文件
- `target_link_libraries(...)` → 依赖关系

**Makefile** 关键信息：
- `CC = gcc` / `CXX = g++` → 编译器
- `CFLAGS` / `CXXFLAGS` → 编译选项
- `LDLIBS` / `LDFLAGS` → 链接库
- `SRC = $(wildcard src/*.c)` → 源文件列表

## 模块边界识别

### C 语言
- 模块 = `.h` + `.c` 文件对
- 头文件 `module.h` 定义公开接口
- 源文件 `module.c` 实现细节
- 头文件保护宏 `#ifndef MODULE_H` 标识模块名
- 前缀约定：`module_function_name()`

### C++ 语言
- 模块 = namespace 或 class
- 头文件定义接口，源文件实现
- namespace 提供逻辑分组
- 前缀约定较少，依赖 namespace 组织

## AST 查询模式

### 公开函数提取

```
# C 公开函数（头文件中声明）
# 用 grep 搜索头文件中的函数声明
pattern: "^[a-zA-Z_].*\(.*\);"

# ast_grep 模式
C:     void $NAME($$$) { $$$ }
C++:   $RET $CLASS::$NAME($$$) { $$$ }
C++:   $RET $NAME($$$) const { $$$ }
```

### 数据类型提取

```
# struct
struct $NAME { $$$ }

# typedef
typedef $$$

# enum
enum $NAME { $$$ }

# C++ class
class $NAME { $$$ }

# C++ template
template <$$$> class $NAME { $$$ }

# C++ using/typedef
using $NAME = $$$;
```

### 错误处理模式

```
# C 返回值检查
if ($VAR == NULL) { $$$ }
if ($VAR < 0) { $$$ }
if ($VAR != 0) { $$$ }

# C++ 异常
try { $$$ } catch ($EXC $$$) { $$$ }

# C++ 错误码
std::error_code $VAR
std::expected<$T, $E>

# C++ optional
std::optional<$T>
```

## C → Rust 常见映射

| C 模式 | Rust 等价 | 注意事项 |
|--------|----------|---------|
| `int *ptr` | `ptr: &i32` 或 `ptr: &mut i32` | 需分析生命周期，可能需要 `Box<T>`, `Rc<T>` |
| `malloc/free` | `Box::new()`, 自动释放 | Rust 所有权系统替代 |
| `struct` | `#[derive(Debug, Clone)] struct` | 添加 derive 宏 |
| `enum` | `enum` | Rust enum 更强大，可携带数据 |
| `typedef` | `type Alias = Original` | 使用 type alias |
| `#define CONSTANT` | `const CONSTANT: Type = value;` | 常量声明 |
| `#define MACRO(x)` | `fn macro(x: Type) -> Ret` | 宏→函数，复杂宏可能需要过程宏 |
| `void func(int *out)` | `fn func() -> Result<T, E>` | 输出参数→返回值 |
| `NULL` | `None`（Option） | 空指针→Option<T> |
| `int return_code` | `Result<T, E>` | 错误码→Result |
| `char *` | `&str` 或 `String` | 注意编码（UTF-8 vs C 字符串） |
| `union` | `enum` + 各变体 | Rust 不直接支持 union（unsafe 可用） |
| `static` | `static` 或 `lazy_static!` | 注意线程安全 |
| `pthread_mutex` | `Mutex<T>` / `RwLock<T>` | std::sync 提供安全原语 |
| `callback(void *ctx)` | `FnMut(&mut Context)` | 闭包替代函数指针 |

## C++ → Rust 常见映射

| C++ 模式 | Rust 等价 | 注意事项 |
|---------|----------|---------|
| `class Foo` | `struct Foo { ... } impl Foo { ... }` | 数据+行为分离 |
| `class Foo : public Bar` | `struct Foo; impl Bar for Foo` | 继承→trait 实现 |
| `virtual void func()` | `fn func(&self)` | virtual→dyn trait 或泛型约束 |
| `template <typename T>` | `fn func<T>(x: T)` | 泛型 |
| `std::vector<T>` | `Vec<T>` | 直接对应 |
| `std::string` | `String` / `&str` | 注意 UTF-8 |
| `std::map<K,V>` | `HashMap<K, V>` / `BTreeMap<K,V>` | 按需选择 |
| `std::unique_ptr<T>` | `Box<T>` | 所有权语义一致 |
| `std::shared_ptr<T>` | `Arc<T>` 或 `Rc<T>` | 按线程/单线程选择 |
| `std::optional<T>` | `Option<T>` | 直接对应 |
| `try/catch` | `Result<T, E>` + `?` 操作符 | 异常→错误传播 |
| `RAII` | Drop trait | 自动资源管理 |
| `namespace foo` | `mod foo` | 模块化 |
| `const` | `const` 或 `static` | 编译期 vs 运行期 |
| `constexpr` | `const fn` | 编译期函数 |
| `std::function` | `Fn()`, `FnMut()`, `dyn Fn()` | 闭包 trait |
| `new/delete` | `Box::new()`, 自动 Drop | 无需手动释放 |

## 技术选型建议

| C/C++ 使用的外部库 | 推荐的 Rust crate | 理由 |
|-------------------|------------------|------|
| libcurl | reqwest | 高层 HTTP 客户端 |
| openssl | rustls / native-tls | TLS 加密 |
| pthread | std::thread / tokio | 内置并发 |
| sqlite3 | rusqlite | SQLite 绑定 |
| libxml2 | quick-xml / roxmltree | XML 解析 |
| json-c / rapidjson | serde_json | JSON 序列化 |
| glib | 直接用标准库 | Rust 标准库已涵盖大部分功能 |
| cmake | cargo build system | Rust 原生构建 |
