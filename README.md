# 简易表达式计算器 — 仓颉语言移植项目

> **课程项目**：仓颉编程语言（C01102）
>
> **原项目**：从 C 语言经典表达式解析器移植至仓颉（Cangjie）语言
>
> **核心算法**：递归下降解析（Recursive Descent Parsing）

---

## 1. 项目概述

本项目是一个**简易表达式计算器**（Expression Calculator），能够解析并计算包含 `+`、`-`、`*`、`/`、`()` 和负号的数学表达式，正确支持运算符优先级和左结合性。

### 1.1 功能特性

| 特性 | 说明 | 示例 |
|------|------|------|
| 四则运算 | 加减乘除 | `3 + 4 * 2` → `11` |
| 括号 | 改变优先级 | `(3 + 4) * 2` → `14` |
| 负号 | 一元负号运算 | `-5 + 3` → `-2` |
| 小数 | 浮点数计算 | `3.5 + 2.5` → `6` |
| 左结合 | 同级运算从左到右 | `10 - 5 - 2` → `3`（而非 `7`） |
| 交互式 | REPL 循环 | 在终端输入表达式即时计算 |

### 1.2 输入 / 输出示例

```
╔══════════════════════════════════╗
║   简易表达式计算器 v1.0          ║
║   仓颉语言移植版                  ║
╚══════════════════════════════════╝

支持的运算: +, -, *, /, (), 负号

calc> 3 + 4 * 2
= 11

calc> (3 + 4) * 2
= 14

calc> 7 + 3 * (10 - 2) / 4
= 13

calc> exit
再见！
```

---

## 2. 项目背景 — 从 C 语言移植

### 2.1 为什么选择这个项目？

表达式计算器是编译原理中**递归下降解析**的经典案例，在《500 Lines or Less》等教材中都有实现。其 C 语言版本代码约 150-200 行，核心逻辑清晰，非常适合用来展示一种新语言的特性。

### 2.2 移植了什么？

| 原 C 语言概念 | 仓颉等效实现 |
|---------------|-------------|
| `enum TokenType` | `Int64` 常量（`TK_NUM`、`TK_ADD` 等） |
| `struct Token` | `class Token` |
| `#define` 宏（ASCII 常量） | `let ASC_ADD: UInt8 = 43` |
| `get_next_token()` | `Lexer.next_token()` 方法 |
| `parse_expr / parse_term / parse_factor` | `Parser.parse_expr / parse_term / parse_factor` |
| `atof()` | 手动实现的 `string_to_float64()` |
| `main` 中的 `while(1)` + `scanf` | `while(true)` + `readln()` |

---

## 3. 架构设计

### 3.1 整体流程

```
输入字符串 "3 + 4 * 2"
       │
       ▼
┌─────────────┐
│   Lexer     │ 词法分析：字符流 → Token 流
│  (lexer.cj) │ Token("Num",3) → Token("Add") → Token("Num",4) → Token("Mul") → Token("Num",2) → Token("End")
└─────────────┘
       │
       ▼
┌─────────────┐
│   Parser    │ 递归下降解析 + 直接求值
│  (eval.cj)  │ expr → term → factor → 计算结果
└─────────────┘
       │
       ▼
    结果: 11.0
```

### 3.2 项目文件结构

```
calculator/
├── README.md              ← 项目说明文档
├── CHANGELOG.md           ← 变更日志
├── LICENSE                ← Apache 2.0 许可证
├── cjpm.toml              ← 仓颉包管理器配置
├── .gitignore             ← Git 忽略规则
├── doc/
│   └── DESIGN.md          ← 设计文档
└── src/
    ├── main.cj            ← 主程序（REPL + 测试）
    ├── lexer.cj           ← 词法分析器
    ├── eval.cj            ← 递归下降解析器 + 求值器
    └── test/              ← 测试目录
```

---

## 4. 核心算法详解

### 4.1 语法规则（EBNF）

```
expr    → term (('+' | '-') term)*
term    → factor (('*' | '/') factor)*
factor  → NUMBER | '(' expr ')' | '-' factor
```

### 4.2 递归下降算法

**核心思想**：语法的每一条规则对应一个函数，函数之间互相调用形成递归。

#### `parse_factor()` — 解析最基础的元素
```
如果是负号    → 递归解析后续因子并取反
如果是数字    → 返回数值
如果是左括号  → 递归解析内部表达式，返回结果
```

#### `parse_term()` — 解析乘除运算
```
先解析一个因子
循环：如果遇到乘/除号 → 解析下一个因子并立即运算
```

#### `parse_expr()` — 解析加减运算
```
先解析一个项（含乘除）
循环：如果遇到加/减号 → 解析下一个项并立即运算
```

### 4.3 运算过程示例：`3 + 4 * 2`

```
parse_expr()
  result = parse_term()
    result = parse_factor() → 3
    当前Token = "+", 非乘除 → 跳出循环，返回 3
  遇到 "+", result = 3 + parse_term()
    result = parse_factor() → 4
    遇到 "*", result = 4 * parse_factor() → 4 * 2 = 8
    返回 8
  result = 3 + 8 = 11
  返回 11
```

---

## 5. 源文件详解

### `lexer.cj` — 词法分析器

- **Token 类型**：8 种类型（数字、加减乘除、括号、结束、错误）
- **Lexer 类**：流式扫描，按需返回 Token
- **string_to_float64()**：手动实现的字符串转浮点数

### `eval.cj` — 递归下降解析器

- **Parser 类**：维护 Lexer 引用和当前 Token
- **三层解析函数**：`parse_expr()` → `parse_term()` → `parse_factor()`
- **calc() 便捷函数**：一行代码完成解析计算

### `main.cj` — 主程序入口

- **REPL 循环**：读取 → 计算 → 输出
- **run_tests()**：9 个自动化测试用例
- **float64_approx_eq()**：浮点数近似比较

---

## 6. 仓颉语言特性展示

| 特性 | 代码示例 |
|------|---------|
| 包声明 | `package Calc` |
| 顶层函数 | `func calc(expr: String): Float64 { ... }` |
| 类定义 | `class Lexer { var input: String ... }` |
| 构造器 | `init(input: String) { this.input = input }` |
| 成员方法 | `func next_token(): Token { ... }` |
| 循环 | `while (pos < size) { ... }` / `for (ch in s) { ... }` |
| 字符串插值 | `println("= ${result}")` |
| 字符串切片 | `input[start..end]` |
| 类型转换 | `Int64(ch)` / `Float64(Int64(ch) - 48)` |
| 列表字面量 | `["Num", "Add", ...]` |
| 标准输入输出 | `readln()` / `println()` / `print()` |

---

## 7. 构建与运行

```shell
# 构建
cjpm build

# 运行
.\target\release\bin\Calc.exe
# 或
cjpm run
```

在程序中输入 `test` 可运行全部 9 个测试用例，输入 `exit` 退出。

---

## 8. 测试结果

```
calc> test

═══════════ 运行测试 ═══════════

  ✓ 1 + 2 = 3
  ✓ 3 + 4 * 2 = 11
  ✓ (3 + 4) * 2 = 14
  ✓ 10 / 2 = 5
  ✓ -5 + 3 = -2
  ✓ 2 * (3 + 4) - 5 = 9
  ✓ 10 - 5 - 2 = 3
  ✓ 3.5 + 2.5 = 6
  ✓ 7 + 3 * (10 - 2) / 4 = 13

★★★★★ 全部 9 个测试通过！ ★★★★★
```

---

## 9. 移植心得体会

### 遇到的困难
1. **API 发现困难**：仓颉 1.0.5 版本文档较少，需通过编译错误推导 API
2. **字符处理差异**：仓颉字符串索引返回 `UInt8` 而非 `Rune`
3. **枚举无等值比较**：不能直接用 `==` 比较枚举值
4. **关键字冲突**：`type` 是仓颉保留关键字

### 解决思路
- 采用**渐进式编译**策略：先写小段代码测试语法，再逐步构建完整项目
- 手动实现 `string_to_float64` 解决字符串解析问题
- 使用 `Int64` 常量代替枚举，更接近 C 语言风格

### 对仓颉语言的体会
仓颉融合了多种现代语言的优点：兼具 C 的底层控制、Java 的面向对象、Rust 的模式匹配，语法清晰简洁。

---

## 参考资源
- [仓颉编程语言官网](https://cangjie-lang.cn/)
- [500 Lines or Less](https://github.com/aosabook/500lines)
