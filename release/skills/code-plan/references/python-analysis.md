# Python 代码分析参考

## 项目结构识别

### 单文件/简单项目

```
project/
├── main.py             # 入口
├── utils.py            # 工具模块
├── models.py           # 数据模型
└── requirements.txt    # 依赖
```

### 包项目（推荐结构）

```
project/
├── pyproject.toml      # 现代 Python 项目配置
├── setup.py            # 传统安装配置
├── requirements.txt    # pip 依赖
├── mypackage/          # 包目录
│   ├── __init__.py     # 包入口
│   ├── models.py       # 数据模型
│   ├── service.py      # 业务逻辑
│   ├── api.py          # 接口层
│   └── utils.py        # 工具函数
├── tests/              # 测试
│   ├── __init__.py
│   └── test_service.py
└── docs/               # 文档
```

### 构建配置解析

**pyproject.toml** 关键信息：
- `[project] name` → 项目名称
- `[project] version` → 版本号
- `[project] dependencies` → 依赖列表
- `[build-system] requires` → 构建依赖

**setup.py** 关键信息：
- `setup(name=, version=)` → 名称和版本
- `install_requires=` → 依赖
- `packages=` → 包列表

**requirements.txt**：
- 每行一个依赖包名和版本约束

## 模块边界识别

### Python 模块化约定

- **文件** = 模块（`models.py` → `models` 模块）
- **目录 + `__init__.py`** = 包（`mypackage/` → `mypackage` 包）
- `__init__.py` 中的 `__all__` → 公开 API 列表
- 文档注释（模块级 docstring）→ 模块说明

### 识别公开 API

- 没有下划线前缀的函数和类 → 公开 API
- `_` 前缀 → 内部使用（约定）
- `__` 前缀 → 私有（名称修饰）
- `__all__` → 明确的公开 API 列表

### Web 框架识别

- **Flask**: `@app.route()` 装饰器 → REST API 端点
- **FastAPI**: `@app.get()`, `@app.post()` → REST API 端点 + 类型提示
- **Django**: `views.py`, `urls.py` → 视图函数和路由
- **aiohttp**: `@app.router.add_get()` → 异步 HTTP 端点

## AST 查询模式

### 公开 API 提取

```
# 公开函数
def $NAME($$$): $$$

# 异步函数
async def $NAME($$$): $$$

# 类
class $NAME($$$): $$$

# dataclass（Python 3.7+）
@dataclass
class $NAME($$$): $$$

# NamedTuple
class $NAME(NamedTuple): $$$

# Protocol / ABC
class $NAME(Protocol): $$$
class $NAME(ABC): $$$
```

### 类型提示分析

```
# 类型注解（Python 3.5+）
def $NAME($ARG: $TYPE) -> $RET: $$$

# 常见类型
List[$T]        → Rust: Vec<T>
Dict[$K, $V]    → Rust: HashMap<K, V>
Set[$T]         → Rust: HashSet<T>
Optional[$T]    → Rust: Option<T>
Union[$A, $B]   → Rust: enum { A(A), B(B) }
Tuple[$A, $B]   → Rust: (A, B)
Callable        → Rust: Fn() / FnMut() / FnOnce()
Any             → 需要具体化（Rust 不支持 Any）
```

### 装饰器分析

```
# Flask
@app.route($$$)

# FastAPI
@app.get($$$) / @app.post($$$) / @app.put($$$) / @app.delete($$$)

# 属性
@property

# 静态方法
@staticmethod

# 类方法
@classmethod

# 缓存
@lru_cache

# 数据验证
@dataclass
```

### 错误处理模式

```
# try/except
try: $$$ except $EXC: $$$

# raise
raise $EXC($$$)

# 自定义异常
class $NAME(Exception): $$$

# contextlib
with $$$ as $VAR: $$$
```

## Python → Rust 常见映射

| Python 模式 | Rust 等价 | 注意事项 |
|-----------|----------|---------|
| `class Foo` | `#[derive(Debug)] struct Foo` | 添加 derive 宏 |
| `def __init__(self, x)` | `impl Foo { fn new(x: Type) -> Self }` | 构造函数惯例 |
| `def method(self, x)` | `fn method(&self, x: Type)` | 显式 self |
| `@staticmethod` | `fn function(x: Type)` | 独立函数 |
| `@classmethod` | `fn new(...) -> Self` | 关联函数 |
| `@property` | `fn field(&self) -> &Type` | getter 方法 |
| `@dataclass` | `#[derive(Debug, Clone, PartialEq)] struct` | derive 宏 |
| `None` | `None`（`Option<T>`） | 空值→Option |
| `Optional[T]` | `Option<T>` | 直接对应 |
| `Union[A, B]` | `enum Custom { A(A), B(B) }` 或 `Either<A, B>` | 标签联合体 |
| `List[T]` | `Vec<T>` | 动态数组 |
| `Dict[K,V]` | `HashMap<K, V>` | 哈希映射 |
| `Set[T]` | `HashSet<T>` | 哈希集合 |
| `Tuple[A, B]` | `(A, B)` | 元组 |
| `str` | `String` / `&str` | 注意编码 |
| `int` | `i32` / `i64` | 需要选择具体大小 |
| `float` | `f64` | 双精度浮点 |
| `bool` | `bool` | 直接对应 |
| `bytes` | `Vec<u8>` / `&[u8]` | 字节序列 |
| `try/except` | `Result<T, E>` + `?` | 异常→错误传播 |
| `raise Exception(msg)` | `Err(AppError::new(msg))` | 抛出异常→返回错误 |
| `with open(f) as fp` | `File::open(f)?` + RAII | 上下文管理器→所有权 |
| `async/await` | `.await` | 几乎相同 |
| `*args, **kwargs` | 不支持 | 需要明确参数 |
| `list comprehension` | `iter().map().collect()` | 迭代器适配器 |
| `dict comprehension` | `HashMap::from_iter(...)` | 手动构建 |
| `lambda x: x + 1` | `|x| x + 1` | 闭包语法 |
| `isinstance(x, Foo)` | `match` 模式匹配 | 更安全的方式 |
| `getattr(self, name)` | 不推荐 | 反射→重新设计 |
| `__slots__` | 直接使用 struct | Rust 默认高效 |
| `typing.Protocol` | `trait Foo` | Protocol→trait |
| `typing.Generic[T]` | `impl<T> Foo<T>` | 泛型 |
| `from dataclasses import dataclass` | `#[derive(Data)]` (使用 derive 宏) | 如需要 serde |
| `import abc` / `ABC` | `trait` | 抽象基类→trait |
| `global VAR` | 不可用 | 全局状态需要其他方案（Mutex, RwLock） |

## Python 特有挑战

### 动态类型 → 静态类型推断

Python 是动态类型语言，分析时需要：

1. **优先依赖类型注解**：如果源码有 type hints（Python 3.5+），直接使用
2. **Docstring 推断**：从函数文档中的 `Args:` 和 `Returns:` 推断类型
3. **使用模式推断**：从函数体中的操作推断类型
4. **标注不确定类型**：无法推断的标注为 `{{待确认类型}}`

### 全局状态处理

Python 中常见的全局/模块级状态：

```python
# Python
_db_connection = None

def get_db():
    global _db_connection
    if _db_connection is None:
        _db_connection = create_connection()
    return _db_connection
```

```rust
// Rust: 使用 once_cell 或 lazy_static
use std::sync::Mutex;
use once_cell::sync::Lazy;

static DB_CONNECTION: Lazy<Mutex<Option<DbConnection>>> = Lazy::new(|| Mutex::new(None));

fn get_db() -> Result<&'static DbConnection, AppError> {
    let mut db = DB_CONNECTION.lock()?;
    if db.is_none() {
        *db = Some(create_connection()?);
    }
    Ok(db.as_ref().unwrap())
}
```

### 鸭子类型 → Trait

Python 的鸭子类型需要转换为 Rust 的 trait 约束：

```python
# Python: 鸭子类型
def process(reader):
    data = reader.read()
    return data.upper()
```

```rust
// Rust: trait 约束
trait Reader {
    fn read(&mut self) -> Result<String, Error>;
}

fn process(reader: &mut impl Reader) -> Result<String, Error> {
    let data = reader.read()?;
    Ok(data.to_uppercase())
}
```

## 技术选型建议

| Python 外部库 | 推荐的 Rust crate | 理由 |
|-------------|------------------|------|
| Flask / Django | axum / actix-web | 高性能 HTTP 框架 |
| FastAPI | axum + serde + validator | 语义最接近 |
| requests | reqwest | HTTP 客户端 |
| SQLAlchemy | sqlx / diesel | 数据库 ORM |
| asyncio | tokio | 异步运行时 |
| pytest | 内置 `#[test]` / cargo test | 测试框架 |
| pydantic | serde + validator | 数据验证 |
| click / argparse | clap | 命令行解析 |
| logging | tracing | 结构化日志 |
| numpy | ndarray | 数值计算 |
| pandas | polars | 数据处理 |
| PIL / Pillow | image | 图像处理 |
| json | serde_json | JSON 处理（事实标准） |
| re | regex | 正则表达式 |
