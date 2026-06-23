package Calc

// =============================================
//  简易表达式计算器 - 递归下降解析器 (Parser)
//  从C语言的递归下降解析器移植到仓颉
// =============================================
//
//  语法规则（EBNF）:
//    expr    → term (('+' | '-') term)*
//    term    → factor (('*' | '/') factor)*
//    factor  → NUMBER | '(' expr ')' | '-' factor

class Parser {
    var lexer: Lexer
    var currentToken: Token

    init(lexer: Lexer) {
        this.lexer = lexer
        this.currentToken = this.lexer.next_token()
    }

    // 读取下一个Token
    func advance() {
        this.currentToken = this.lexer.next_token()
    }

    // factor → NUMBER | '(' expr ')' | '-' factor
    func parse_factor(): Float64 {
        let t = this.currentToken.tokType

        if (t == TK_SUB) {
            this.advance()
            return -this.parse_factor()
        }

        if (t == TK_NUM) {
            let value = this.currentToken.value
            this.advance()
            return value
        }

        if (t == TK_LPAREN) {
            this.advance()
            let result = this.parse_expr()
            this.advance()
            return result
        }

        println("语法错误：意外的Token (${token_to_string(t)})")
        return 0.0
    }

    // term → factor (('*' | '/') factor)*
    func parse_term(): Float64 {
        var result = this.parse_factor()

        while (true) {
            let t = this.currentToken.tokType
            if (t == TK_MUL) {
                this.advance()
                result = result * this.parse_factor()
            } else if (t == TK_DIV) {
                this.advance()
                let divisor = this.parse_factor()
                if (divisor == 0.0) {
                    println("错误：除数为零")
                    return 0.0
                }
                result = result / divisor
            } else {
                break
            }
        }

        return result
    }

    // expr → term (('+' | '-') term)*
    func parse_expr(): Float64 {
        var result = this.parse_term()

        while (true) {
            let t = this.currentToken.tokType
            if (t == TK_ADD) {
                this.advance()
                result = result + this.parse_term()
            } else if (t == TK_SUB) {
                this.advance()
                result = result - this.parse_term()
            } else {
                break
            }
        }

        return result
    }

    // 计算表达式入口
    func evaluate(): Float64 {
        let result = this.parse_expr()
        let t = this.currentToken.tokType
        if (t != TK_END && t != TK_ERR) {
            println("警告：表达式末尾有多余字符")
        }
        return result
    }
}

// 便捷函数：直接计算表达式字符串
func calc(expression: String): Float64 {
    let lexer = Lexer(expression)
    let parser = Parser(lexer)
    return parser.evaluate()
}
