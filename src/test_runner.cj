package Calc

// =============================================
//  测试辅助模块 — 提供额外的边界测试用例
//  用于验证计算器在特殊场景下的正确性
// =============================================

// 运行额外的边缘测试用例
func run_edge_tests() {
    println()
    println("═══════════ 额外边缘测试 ═══════════")
    println()

    var passed: Int64 = 0
    var total: Int64 = 6

    // 测试1: 连续运算
    let r1 = calc("1 + 2 + 3 + 4")
    let e1: Float64 = 10.0
    if (float64_approx_eq(r1, e1)) {
        println("  ✓ 1 + 2 + 3 + 4 = 10")
        passed += 1
    } else {
        println("  ✗ 1 + 2 + 3 + 4 = ${r1} (期望 10)")
    }

    // 测试2: 多层嵌套括号
    let r2 = calc("((1 + 2) * (3 + 4))")
    let e2: Float64 = 21.0
    if (float64_approx_eq(r2, e2)) {
        println("  ✓ ((1 + 2) * (3 + 4)) = 21")
        passed += 1
    } else {
        println("  ✗ ((1 + 2) * (3 + 4)) = ${r2} (期望 21)")
    }

    // 测试3: 连续负号
    let r3 = calc("--5")
    let e3: Float64 = 5.0
    if (float64_approx_eq(r3, e3)) {
        println("  ✓ --5 = 5")
        passed += 1
    } else {
        println("  ✗ --5 = ${r3} (期望 5)")
    }

    // 测试4: 小数乘法
    let r4 = calc("0.5 * 0.5")
    let e4: Float64 = 0.25
    if (float64_approx_eq(r4, e4)) {
        println("  ✓ 0.5 * 0.5 = 0.25")
        passed += 1
    } else {
        println("  ✗ 0.5 * 0.5 = ${r4} (期望 0.25)")
    }

    // 测试5: 零除以负数
    let r5 = calc("0 / -5")
    let e5: Float64 = 0.0
    if (float64_approx_eq(r5, e5)) {
        println("  ✓ 0 / -5 = 0")
        passed += 1
    } else {
        println("  ✗ 0 / -5 = ${r5} (期望 0)")
    }

    // 测试6: 整数除法带小数结果
    let r6 = calc("10 / 4")
    let e6: Float64 = 2.5
    if (float64_approx_eq(r6, e6)) {
        println("  ✓ 10 / 4 = 2.5")
        passed += 1
    } else {
        println("  ✗ 10 / 4 = ${r6} (期望 2.5)")
    }

    println()
    if (passed == total) {
        println("★★★★★ 全部 ${total} 个边缘测试通过！ ★★★★★")
    } else {
        println("测试结果: ${passed}/${total} 通过")
    }
    println()
}
