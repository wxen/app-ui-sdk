// SPDX-License-Identifier: MIT
#if canImport(Darwin)
import AppUI
import XCTest

final class ReplyQuoteTests: XCTestCase {
    func testVisibleQuotation() {
        let md = "A correction\n> **Keep** [this](https://example.org).\n> 2028 年春に公開します。\nDone."
        let parts = ReplyMarkdown.paragraphs(md)
        XCTAssertEqual(parts.map(\.quoted), [false, true, true, false])
        XCTAssertEqual(parts.map(\.text), ["A correction","**Keep** [this](https://example.org).",
                                           "2028 年春に公開します。","Done."])
        let plain = "A correction\nKeep this.\n2028 年春に公開します。\nDone."
        XCTAssertEqual(ReplyMarkdown.plainText(md), plain)
        XCTAssertEqual(ReplyMarkdown.readingText(md), plain)
        XCTAssertEqual(ReplyMarkdown.readingText("> Text only"), "Text only")
        XCTAssertEqual(ReplyMarkdown.plainText("   > 2027 年示例。"), "2027 年示例。")
    }

    func testNoLostComparisonOrSplitOperator() {
        for value in [">", "> 10 kg", "> 5%", "> -30", "> 0.1", ">2", ">= 7", "> ¥45", "> .5", "> 2024 年",
                      "> > nested", "    > literal", "x > y"] {
            XCTAssertEqual(ReplyMarkdown.plainText(value), value)
            XCTAssertEqual(ReplyMarkdown.readingText(value), value)
            XCTAssertFalse(ReplyMarkdown.paragraphs(value).contains(where: \.quoted))
        }
        XCTAssertFalse(ReplyMarkdown.paragraphs("> velocity", streaming: true, seam: .withinLine)[0].quoted)
        XCTAssertTrue(ReplyMarkdown.paragraphs("> velocity", streaming: true, seam: .line)[0].quoted)
        XCTAssertEqual(ReplyMarkdown.plainText("~~~text\n> keep\n~~~"), "> keep")
    }
}
#endif
