package Calc

// =============================================
//  简易表达式计算器 - 主程序入口
//  从C语言REPL（Read-Eval-Print Loop）移植
// =============================================

main(): Int64 {
    println("╔══════════════════════════════════╗")
    println("║   简易表达式计算器 v1.0          ║")
    println("║   仓颉语言移植版                  ║")
    println("╚══════════════════════════════════╝")
    println()
    println("支持的运算: +, -, *, /, (), 负号")
    println("支持整数和小数")
    println()
    println("命令:")
    println("  exit/quit  - 退出")
    println("  test       - 运行测试")
    println()

    while (true) {
        print("calc> ")

        let input = readln()

        if (input == "exit" || input == "quit") {
            println("再见！")
            break
        }

        if (input == "test") {
            run_tests()
            continue
        }

        if (input.size == 0) {
            continue
        }

        let result = calc(input)
        println("= ${result}")
        println()
    }

    return 0
}

// 测试用例
func run_tests() {
    println()
    println("═══════════ 运行测试 ═══════════")
    println()

    var passed: Int64 = 0
    var total: Int64 = 9

    // 测试1: 基本加法
    let r1 = calc("1 + 2")
    let e1: Float64 = 3.0
    if (float64_approx_eq(r1, e1)) {
        println("  ✓ 1 + 2 = 3")
        passed += 1
    } else {
        println("  ✗ 1 + 2 = ${r1} (期望 3)")
    }

    // 测试2: 运算符优先级
    let r2 = calc("3 + 4 * 2")
    let e2: Float64 = 11.0
    if (float64_approx_eq(r2, e2)) {
        println("  ✓ 3 + 4 * 2 = 11")
        passed += 1
    } else {
        println("  ✗ 3 + 4 * 2 = ${r2} (期望 11)")
    }

    // 测试3: 括号改变优先级
    let r3 = calc("(3 + 4) * 2")
    let e3: Float64 = 14.0
    if (float64_approx_eq(r3, e3)) {
        println("  ✓ (3 + 4) * 2 = 14")
        passed += 1
    } else {
        println("  ✗ (3 + 4) * 2 = ${r3} (期望 14)")
    }

    // 测试4: 除法
    let r4 = calc("10 / 2")
    let e4: Float64 = 5.0
    if (float64_approx_eq(r4, e4)) {
        println("  ✓ 10 / 2 = 5")
        passed += 1
    } else {
        println("  ✗ 10 / 2 = ${r4} (期望 5)")
    }

    // 测试5: 负数
    let r5 = calc("-5 + 3")
    let e5: Float64 = -2.0
    if (float64_approx_eq(r5, e5)) {
        println("  ✓ -5 + 3 = -2")
        passed += 1
    } else {
        println("  ✗ -5 + 3 = ${r5} (期望 -2)")
    }

    // 测试6: 复合表达式
    let r6 = calc("2 * (3 + 4) - 5")
    let e6: Float64 = 9.0
    if (float64_approx_eq(r6, e6)) {
        println("  ✓ 2 * (3 + 4) - 5 = 9")
        passed += 1
    } else {
        println("  ✗ 2 * (3 + 4) - 5 = ${r6} (期望 9)")
    }

    // 测试7: 减法左结合
    let r7 = calc("10 - 5 - 2")
    let e7: Float64 = 3.0
    if (float64_approx_eq(r7, e7)) {
        println("  ✓ 10 - 5 - 2 = 3")
        passed += 1
    } else {
        println("  ✗ 10 - 5 - 2 = ${r7} (期望 3)")
    }

    // 测试8: 小数
    let r8 = calc("3.5 + 2.5")
    let e8: Float64 = 6.0
    if (float64_approx_eq(r8, e8)) {
        println("  ✓ 3.5 + 2.5 = 6")
        passed += 1
    } else {
        println("  ✗ 3.5 + 2.5 = ${r8} (期望 6)")
    }

    // 测试9: 复杂表达式
    let r9 = calc("7 + 3 * (10 - 2) / 4")
    let e9: Float64 = 13.0
    if (float64_approx_eq(r9, e9)) {
        println("  ✓ 7 + 3 * (10 - 2) / 4 = 13")
        passed += 1
    } else {
        println("  ✗ 7 + 3 * (10 - 2) / 4 = ${r9} (期望 13)")
    }

    println()
    if (passed == total) {
        println("★★★★★ 全部 ${total} 个测试通过！ ★★★★★")
    } else {
        println("测试结果: ${passed}/${total} 通过")
    }
    println()
}

// 浮点数近似比较
func float64_approx_eq(a: Float64, b: Float64): Bool {
    let diff = a - b
    if (diff < 0.0) {
        return -diff < 0.0001
    }
    return diff < 0.0001
}
