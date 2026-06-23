package Calc

// ==========================================
//  简易表达式计算器 - 词法分析器 (Lexer)
//  从C语言的字符级词法分析器移植到仓颉
// ==========================================

// Token类型常量（对应C语言的 enum TokenType）
let TK_NUM: Int64 = 0     // 数字
let TK_ADD: Int64 = 1     // +
let TK_SUB: Int64 = 2     // -
let TK_MUL: Int64 = 3     // *
let TK_DIV: Int64 = 4     // /
let TK_LPAREN: Int64 = 5  // (
let TK_RPAREN: Int64 = 6  // )
let TK_END: Int64 = 7     // 输入结束
let TK_ERR: Int64 = 8     // 错误

let TOKEN_NAMES: Array<String> = [
    "Num", "Add", "Sub", "Mul", "Div",
    "LParen", "RParen", "End", "Error"
]

func token_to_string(t: Int64): String {
    if (t >= 0 && t < TOKEN_NAMES.size) {
        return TOKEN_NAMES[t]
    }
    return "Unknown"
}

// Token类 - 对应C语言的 struct Token
class Token {
    var tokType: Int64
    var value: Float64

    init(tokType: Int64) {
        this.tokType = tokType
        this.value = 0.0
    }

    init(tokType: Int64, value: Float64) {
        this.tokType = tokType
        this.value = value
    }
}

// ASCII字符常量（对应C语言的 #define 宏）
let ASC_ZERO: UInt8 = 48
let ASC_NINE: UInt8 = 57
let ASC_DOT: UInt8 = 46
let ASC_ADD: UInt8 = 43
let ASC_SUB: UInt8 = 45
let ASC_MUL: UInt8 = 42
let ASC_DIV: UInt8 = 47
let ASC_LPAREN: UInt8 = 40
let ASC_RPAREN: UInt8 = 41
let ASC_SPACE: UInt8 = 32
let ASC_TAB: UInt8 = 9
let ASC_NL: UInt8 = 10
let ASC_CR: UInt8 = 13

func is_digit(c: UInt8): Bool {
    return c >= ASC_ZERO && c <= ASC_NINE
}

func is_whitespace(c: UInt8): Bool {
    return c == ASC_SPACE || c == ASC_TAB || c == ASC_NL || c == ASC_CR
}

// Lexer类 - 流式词法分析器（每次读取一个Token）
// 对应C语言中的 get_next_token() 函数模式
class Lexer {
    var input: String
    var pos: Int64

    init(input: String) {
        this.input = input
        this.pos = 0
    }

    func skip_whitespace() {
        while (this.pos < this.input.size) {
            let c = this.input[this.pos]
            if (is_whitespace(c)) {
                this.pos += 1
            } else {
                break
            }
        }
    }

    func parse_number(start: Int64): Token {
        var end = start
        end += 1
        while (end < this.input.size && is_digit(this.input[end])) {
            end += 1
        }
        if (end < this.input.size && this.input[end] == ASC_DOT) {
            end += 1
            while (end < this.input.size && is_digit(this.input[end])) {
                end += 1
            }
        }
        let numStr = this.input[start..end]
        this.pos = end
        let value = string_to_float64(numStr)
        return Token(TK_NUM, value)
    }

    func next_token(): Token {
        this.skip_whitespace()

        if (this.pos >= this.input.size) {
            return Token(TK_END)
        }

        let c = this.input[this.pos]

        if (is_digit(c)) {
            return this.parse_number(this.pos)
        }

        this.pos += 1

        if (c == ASC_ADD) { return Token(TK_ADD) }
        if (c == ASC_SUB) { return Token(TK_SUB) }
        if (c == ASC_MUL) { return Token(TK_MUL) }
        if (c == ASC_DIV) { return Token(TK_DIV) }
        if (c == ASC_LPAREN) { return Token(TK_LPAREN) }
        if (c == ASC_RPAREN) { return Token(TK_RPAREN) }

        return Token(TK_ERR)
    }
}

// 字符串转浮点数（手动实现，对应C语言 atof 函数）
func string_to_float64(s: String): Float64 {
    var result: Float64 = 0.0
    var after_dot: Bool = false
    var fraction: Float64 = 0.1

    for (ch in s) {
        if (ch == ASC_DOT) {
            after_dot = true
        } else {
            let d = Float64(Int64(ch) - 48)
            if (after_dot) {
                result = result + d * fraction
                fraction = fraction / 10.0
            } else {
                result = result * 10.0 + d
            }
        }
    }

    return result
}
