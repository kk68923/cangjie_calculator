# 简易表达式计算器 — 设计文档

## 1. 架构设计

### 1.1 整体架构

本项目采用**管道过滤器**（Pipes and Filters）架构模式，共分为三层：

```
┌──────────┐     Token流     ┌──────────┐    数值结果    ┌──────────┐
│  Lexer   │ ──────────────→ │  Parser  │ ────────────→ │  Main    │
│ (词法分  │                 │ (递归下降 │               │ (REPL)   │
│  析器)   │                 │  解析器)  │               │          │
└──────────┘                 └──────────┘               └──────────┘
```

每层只与相邻层交互：
- **Main** → 调用 **Parser** 的 `calc()` 函数
- **Parser** → 调用 **Lexer** 的 `next_token()` 方法
- **Lexer** → 对输入的字符串做字符级扫描

### 1.2 模块职责

| 模块 | 职责 | 输入 | 输出 |
|------|------|------|------|
| `lexer.cj` | 字符扫描、Token 化 | `String`（表达式字符串） | `Token`（词法单元流） |
| `eval.cj` | 语法分析、即时求值 | `Token` 流 | `Float64`（计算结果） |
| `main.cj` | 用户交互（REPL）、测试 | 用户键盘输入 | 控制台输出 |

---

## 2. 关键数据结构

### 2.1 Token（词法单元）

```cangjie
class Token {
    var tokType: Int64    // 类型（数字、运算符、括号...）
    var value: Float64    // 数值（仅类型为数字时使用）
}
```

Token 类型用 `Int64` 常量表示：
```
TK_NUM=0  TK_ADD=1  TK_SUB=2  TK_MUL=3  TK_DIV=4
TK_LPAREN=5  TK_RPAREN=6  TK_END=7  TK_ERR=8
```

### 2.2 Token 之间的比较

仓颉的 `enum` 不支持 `==` 运算符，故改用 `Int64` 常量 + `if` 比较，
这是从 C 语言的 `#define` 宏 + `enum` 模式直接移植的。

---

## 3. 算法设计详解

### 3.1 递归下降解析

采用**自顶向下递归下降**（Top-Down Recursive Descent）解析算法。

**语法规则（EBNF 形式）**：

```
expr    → term { ('+' | '-') term }
term    → factor { ('*' | '/') factor }
factor  → NUMBER | '(' expr ')' | '-' factor
```

**每条规则对应一个函数**，函数之间相互调用形成递归：

```
parse_expr() ──调用──→ parse_term() ──调用──→ parse_factor()
     ↑                                              │
     └──────────────── 递归（括号）────────────────┘
```

### 3.2 运算符优先级实现

优先级的实现在于函数调用链：

```
高优先级（先计算）     factor：数字、括号、负号
                      ↓
中优先级（次计算）     term：* 和 /
                      ↓
低优先级（后计算）     expr：+ 和 -
```

`expr` 调用 `term`，`term` 调用 `factor`。底层 `factor` 中的计算先完成，
因此 `* /` 先于 `+ -` 执行。

### 3.3 左结合性实现

`parse_term` 和 `parse_expr` 采用**循环结构**实现左结合：

```cangjie
func parse_term(): Float64 {
    var result = parse_factor()
    while (下一个Token是 * 或 / ) {
        result = result * / parse_factor()  // 立即运算，左结合
    }
    return result
}
```

以 `10 - 5 - 2` 为例：
```
parse_expr:
  result = parse_term() → 10
  遇到 -, result = 10 - parse_term() → 10 - 5 = 5
  遇到 -, result = 5 - parse_term() → 5 - 2 = 3
  → 正确结果 3（而非 10-(5-2)=7）
```

### 3.4 词法分析算法

流式扫描，按需返回 Token：

```
next_token():
  1. 跳过空白字符
  2. 如果位置 ≥ 字符串长度 → 返回 TK_END
  3. 读取当前字符
  4. 如果是数字 → 解析完整数字（含小数点）→ 返回 TK_NUM
  5. 如果是运算符/括号 → 返回对应 Token
  6. 否则 → 返回 TK_ERR
```

---

## 4. 错误处理

本项目的错误处理分为三个层次：

| 层次 | 错误类型 | 处理方式 |
|------|---------|---------|
| Lexer | 非法字符 | 返回 `TK_ERR` Token |
| Parser | 语法错误 | 打印错误信息，返回 `0.0` |
| Parser | 除数为零 | 打印错误信息，返回 `0.0` |
| Main | 输入为空 | 跳过，继续提示 |

---

## 5. 从 C 语言到仓颉的移植映射

| 原 C 语言写法 | 仓颉写法 | 说明 |
|---------------|---------|------|
| `enum TokenType { NUM, ADD, ... }` | `let TK_NUM: Int64 = 0` | 改用 Int64 常量 |
| `struct Token { ... }` | `class Token { ... }` | 仓颉使用 class |
| `#define '+' 43` | `let ASC_ADD: UInt8 = 43` | 仓颉顶层常量 |
| `while(isspace(*p)) p++;` | `while (is_whitespace(c)) { this.pos += 1 }` | 面向对象风格 |
| `double parse_expr()` | `func parse_expr(): Float64` | 仓颉的返回类型后置 |
| `scanf("%s", buf)` | `let input = readln()` | 标准输入函数 |
| `printf("= %f\n", result)` | `println("= ${result}")` | 字符串插值 |
| `atof(str)` | 手动 `string_to_float64` | 仓颉标准库暂缺 |

---

## 6. 项目文件结构

```
calculator/
├── README.md          # 项目说明文档
├── CHANGELOG.md       # 变更日志
├── LICENSE            # Apache 2.0 许可证
├── cjpm.toml          # 仓颉包管理器配置
├── .gitignore         # Git 忽略规则
├── doc/
│   └── DESIGN.md      # 本文件 — 设计文档
└── src/
    ├── main.cj        # 主程序（REPL + 测试）
    ├── lexer.cj       # 词法分析器
    ├── eval.cj        # 递归下降解析器 + 求值器
    └── test/          # 测试目录
```

---

## 7. 编译与运行

```shell
# 编译
cjpm build

# 运行
.\target\release\bin\Calc.exe
# 或
cjpm run
```
