// SPDX-License-Identifier: MIT
#if canImport(Darwin)
import AppUI
import XCTest

final class ReplyListTests: XCTestCase {
    typealias Reply = ReplyMarkdown

    func testSeparateItineraries() {
        let sample = """
        - **上午行程**
          - 小火车 10 点
          - 车票 ¥12
          - 步行 2 公里
        - **下午行程**
            - 午餐 ¥100
            - 花园 2 点
            - 门票 ¥8
            - 步行 4 公里
        """
        let words = ["上午行程", "小火车 10 点", "车票 ¥12", "步行 2 公里",
                     "下午行程", "午餐 ¥100", "花园 2 点", "门票 ¥8", "步行 4 公里"]
        let depths = [0, 1, 1, 1, 0, 1, 1, 1, 1]
        for live in [false, true] {
            let rows = Reply.paragraphs(sample, streaming: live)
            XCTAssertEqual(rows.map(\.listDepth), depths)
            XCTAssertEqual(rows.map(\.style), Array(repeating: .item("•"), count: 9))
            XCTAssertEqual(rows.map { String(Reply.inline($0.text).characters) }, words)
        }
        let selected = zip(depths, words).map { ($0 == 0 ? "• " : "  • ") + $1 }
        XCTAssertEqual(Reply.plainText(sample), selected.joined(separator: "\n"))
        XCTAssertEqual(Reply.readingText(sample), words.joined(separator: "\n"))
    }

    func testMixedMarkersAndDedents() {
        for width in 2...4 {
            let space = String(repeating: " ", count: width)
            let source = ["7. Main", space + "+ Child", space + space + "12) Detail",
                          space + space + "* Next", space + "03. Review", "9) Done"].joined(separator: "\r\n")
            let rows = Reply.paragraphs(source)
            XCTAssertEqual(rows.map(\.listDepth), [0, 1, 2, 2, 1, 0])
            XCTAssertEqual(rows.map(\.style), [.item("7."), .item("•"), .item("12)"),
                                              .item("•"), .item("03."), .item("9)")])
            XCTAssertEqual(Reply.plainText(source), "7. Main\n  • Child\n    12) Detail\n    • Next\n  03. Review\n9) Done")
            XCTAssertEqual(Reply.readingText(source), "7. Main\nChild\n12) Detail\nNext\n03. Review\n9) Done")
        }
        let ordered = "8) Proof\n   17. First\n   20) Second\n9. Print"
        XCTAssertEqual(Reply.plainText(ordered), "8) Proof\n  17. First\n  20) Second\n9. Print")
        XCTAssertEqual(Reply.readingText(ordered), "8) Proof\n17. First\n20) Second\n9. Print")
    }

    func testParagraphsAndCode() {
        let source = "- Parent\n\n  - Loose child\n\nMore text.\n  - New root\n## Header\n  - Another root"
        let rows = Reply.paragraphs(source)
        XCTAssertEqual(rows.map(\.listDepth), [0, 1, 0, 0, 0, 0])
        XCTAssertEqual(rows.map(\.style), [.item("•"), .item("•"), .body, .item("•"), .heading(2), .item("•")])
        XCTAssertEqual(Reply.plainText(source), "• Parent\n\n  • Loose child\n\nMore text.\n• New root\nHeader\n• Another root")
        XCTAssertEqual(Reply.paragraphs("- Parent\n\n\n  - New group").map(\.listDepth), [0, 0])
        let ordinary = "Intro.  End.\n\nSecond paragraph."
        XCTAssertEqual(Reply.readingText(ordinary), ordinary)
        let continuation = "A paragraph\n    - continuation\nAfter"
        XCTAssertEqual(Reply.plainText("- Group\n\n" + continuation), "• Group\n\n" + continuation)
        XCTAssertEqual(Reply.readingText("- Group\n\n" + continuation), "Group\n" + continuation)

        let code = "    - **literal**\n    1. width**2 + height**2"
        let snippet = "- Parent\n\n" + code + "\n\n- Next"
        XCTAssertEqual(Reply.paragraphs(snippet).map(\.style), [.item("•"), .literal, .literal, .item("•")])
        XCTAssertEqual(Reply.plainText(snippet), "• Parent\n\n" + code + "\n\n• Next")
        XCTAssertEqual(Reply.readingText(snippet), "Parent\n" + code + "\nNext")
        let fenced = "~~~txt\n- Parent\n  - **literal**\n    1. x**2\n~~~"
        XCTAssertEqual(Reply.plainText(fenced), "- Parent\n  - **literal**\n    1. x**2")
        XCTAssertEqual(Reply.readingText(fenced), Reply.plainText(fenced))
    }

    func testPhysicalLineAndStreamingBoundary() {
        let before = "1. Print options\n"
        for width in 2...3 {
            let next = String(repeating: " ", count: width) + "- Price\n    4) Tax\n2. Schedule"
            let seam = Reply.Seam.after(before, next: next)
            let tail = Reply.paragraphs(next, streaming: true, seam: seam)
            let complete = Reply.paragraphs(before + next)
            XCTAssertEqual(seam, .line)
            XCTAssertEqual(tail, Array(complete.dropFirst()))
        }
        for start in ["  - Amount", "    + Amount", "   2. Price", "# Label"] {
            let next = start + "\n- Parent\n   * Child"
            let rows = Reply.paragraphs(next, streaming: true, seam: .withinLine)
            XCTAssertEqual(rows.map(\.style), [.body, .item("•"), .item("•")])
            XCTAssertEqual(rows.first?.text, start)
            XCTAssertEqual(rows.map(\.listDepth), [0, 0, 1])
        }
        XCTAssertEqual(Reply.paragraphs("  - New group", streaming: true, seam: .paragraph).first?.listDepth, 0)
    }

    func testPricesArithmeticAndLinks() {
        let raw = "- Estimate\n  - ¥350\n  + $7.50\n  - .5\n  * 3\n  - 15%\n  - [Quote](https://example.invalid/) 2*x + 3*y\n  - `2**3`"
        let rows = Reply.paragraphs(raw)
        XCTAssertEqual(rows.map(\.style), [.item("•"), .body, .item("•"), .item("•")])
        XCTAssertEqual(rows.map(\.listDepth), [0, 0, 1, 1])
        let amounts = "  - ¥350\n  + $7.50\n  - .5\n  * 3\n  - 15%"
        XCTAssertEqual(Reply.plainText(raw), "• Estimate\n" + amounts + "\n  • Quote 2*x + 3*y\n  • 2**3")
        XCTAssertEqual(Reply.readingText(raw), "Estimate\n" + amounts + "\nQuote 2*x + 3*y\n2**3")
    }

    func testBoundedDepthAndLiteralFallback() {
        let source = "- A\n  - B\n    - C\n      - D\n        - E\n          - F\n  - G\n- H"
        let rows = Reply.paragraphs(source)
        XCTAssertEqual(rows.map(\.listDepth), [0, 1, 2, 2, 2, 0, 1, 0])
        XCTAssertEqual(rows[5].style, .literal)
        XCTAssertEqual(rows[5].text, "          - F")
        for live in [false, true] {
            let long = String(repeating: "- A\n  - B\n", count: 400) + "Final line"
            let items = Reply.paragraphs(long, streaming: live)
            XCTAssertLessThanOrEqual(items.count, 258)
            XCTAssertTrue(items.allSatisfy { (0...2).contains($0.listDepth) })
            XCTAssertTrue(items.last?.text.hasSuffix("Final line") == true)
        }
    }
}
#endif
