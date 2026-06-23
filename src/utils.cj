package Calc

// =============================================
//  工具函数模块 — 提供通用的辅助函数
// =============================================

// ASCII字符常量
let ASC_DOT: UInt8 = 46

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
