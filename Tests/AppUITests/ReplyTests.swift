// SPDX-License-Identifier: MIT
#if canImport(SwiftUI) && canImport(Darwin)
import AppUI
import SwiftUI
import XCTest

private typealias Link = AttributeScopes.FoundationAttributes.LinkAttribute
private typealias Intent = AttributeScopes.FoundationAttributes.InlinePresentationIntentAttribute
private typealias Underline = AttributeScopes.SwiftUIAttributes.UnderlineStyleAttribute
private typealias Typeface = AttributeScopes.SwiftUIAttributes.FontAttribute

final class ReplyTests: XCTestCase {
    typealias Reply = ReplyMarkdown

    func testParagraphBoundaryAndContinuation() {
        let source = "### 予算\r\n金額を確認。\r\n- **今日**\r\n1. 明日"
        for live in [false, true] {
            let lines = Reply.paragraphs(source, streaming: live)
            XCTAssertEqual(lines.map(\.style), [.heading(3), .body, .item("•"), .item("1.")])
            XCTAssertEqual(lines.map(\.text), ["予算", "金額を確認。", "**今日**", "明日"])
        }
        let fragment = "# tag\n## Actual heading"
        let seam = Reply.Seam.after("find ", next: fragment)
        XCTAssertEqual(seam, .withinLine)
        let lines = Reply.paragraphs(fragment, streaming: true, seam: seam)
        XCTAssertEqual(lines.map(\.style), [.body, .heading(2)])
        XCTAssertEqual(lines.first?.text, "# tag")
        XCTAssertEqual(Reply.Seam.after("old\n", next: "\nnew"), .paragraph)
    }

    func testStrongRangesAndLinks() {
        let text = "见**「原件」**与**“复件”**，比上周多**+20%**。请看[来源](https://example.org/doc)。"
        let answer = ReplyTypography.display(text, size: 18, design: .serif)
        XCTAssertEqual(String(answer.characters), "见「原件」与“复件”，比上周多+20%。请看来源。")
        let emphasized = answer.runs.compactMap { run -> String? in
            guard run[Intent.self]?.contains(.stronglyEmphasized) == true else { return nil }
            XCTAssertEqual(run[Typeface.self], .system(size: 18, weight: .semibold, design: .serif))
            return String(answer[run.range].characters)
        }
        XCTAssertEqual(emphasized, ["「原件」", "“复件”", "+20%"])
        XCTAssertEqual(answer.runs.compactMap { $0[Link.self]?.absoluteString }, ["https://example.org/doc"])
        for run in answer.runs { XCTAssertEqual(run[Underline.self] != nil, run[Link.self] != nil) }
    }

    func testNumericReadingAndEscapedEmphasis() {
        let formulas = ["width**2 + height**2", "长*宽*高", "2*x + 3*y", "2**n + 2**m",
                        "10~20, 3~4", "- $25.00\n+ €5", "x**2 + y**2"]
        for formula in formulas { XCTAssertEqual(Reply.readingText(formula), formula) }
        XCTAssertEqual(Reply.readingText("门票**20 元**，**范围：**5~10 岁"), "门票20 元，范围：5~10 岁")
        XCTAssertEqual(Reply.readingText(#"Literal \*\*x\*\* and **重点**"#), "Literal **x** and 重点")
    }

    func testSpeechDistinguishesFencesFromProse() {
        let code = "# comment\nprint(\"**literal**\")\nreturn 2**k"
        let text = "### 結果\n1. [記録](https://example.org/k?q=20)\n2. **確認**\n~~~py\n"
            + code + "\n~~~\n- Next"
        XCTAssertEqual(Reply.readingText(text), "結果\n1. 記録\n2. 確認\n" + code + "\nNext")
        XCTAssertEqual(Reply.readingText("~~~swift\nlet x = 4*5"), "let x = 4*5")
    }

    func testTableReadingAndSpokenHeading() {
        let data = "Item | Price\n---|---:\n[Map](https://example.org/map) | **3**\nA \\| B | 10~20"
        guard case .table(let table) = Reply.blocks(data).first else { return XCTFail("Missing table") }
        XCTAssertEqual(table.source, data)
        XCTAssertEqual(table.columns, [.leading, .trailing])
        XCTAssertEqual(Reply.readingText(data), "Item\tPrice\nMap\t3\nA | B\t10~20")
        let heading = Reply.inline("[Location](https://example.org/heading)")
        let map = Reply.inline(table.rows[1][0])
        let spoken = Reply.spokenValue(map, under: heading)
        XCTAssertEqual(String(spoken.characters), "Location, Map")
        XCTAssertEqual(spoken.runs.compactMap { $0[Link.self]?.absoluteString }, ["https://example.org/map"])
        XCTAssertEqual(Reply.spoken(map, under: map), "Map")
    }

    func testContinuousPlainTextForSelection() {
        let raw = """
        ## 試印
        **価格：**10~20 元。

        - [说明](https://example.org/hidden)
        - 长**2 + 宽**2
        3. Recheck
        7. Save

        Item | Price
        --- | ---
        A | 15
        ~~~swift
        let text = "**verbatim**"
        ~~~
        完成 👩🏽‍💻
        """
        let plain = Reply.plainText(raw)
        XCTAssertEqual(plain, "試印\n価格：10~20 元。\n\n• 说明\n• 长**2 + 宽**2\n3. Recheck\n7. Save\n\nItem\tPrice\nA\t15\n\nlet text = \"**verbatim**\"\n\n完成 👩🏽‍💻")
        XCTAssertEqual(Reply.readingText(raw), "試印\n価格：10~20 元。\n说明\n长**2 + 宽**2\n3. Recheck\n7. Save\nItem\tPrice\nA\t15\nlet text = \"**verbatim**\"\n完成 👩🏽‍💻")
        XCTAssertTrue(raw.contains("https://example.org/hidden"))
        XCTAssertEqual(Reply.plainText("alpha\n\nbeta"), "alpha\n\nbeta")
    }

    func testEmptyLabelDoesNotExposeItsDestination() {
        for input in ["[ ](https://example.org/hidden)", "[](https://example.org/doc)",
                      "~~~swift\n~~~", "~~~"] {
            XCTAssertEqual(Reply.readingText(input), "")
        }
        let visible = "https://example.org/manual"
        XCTAssertEqual(Reply.readingText(visible), visible)
        XCTAssertEqual(Reply.readingText("~~~text\n" + visible + "\n~~~"), visible)
        XCTAssertEqual(Reply.readingText("A [source](https://example.org/manual) here."), "A source here.")
    }

    func testPlainAndOversizedTextAreStable() {
        for input in ["", "  ", "Normal text.\r\n第二行", "👩🏽‍💻", "**", String(repeating: "**文**", count: 12_000)] {
            XCTAssertEqual(Reply.readingText(input), input)
        }
        let long = "### title\n" + String(repeating: "文", count: 4_000)
        XCTAssertEqual(Reply.paragraphs(long, streaming: true).first?.style, .literal)
        XCTAssertEqual(Reply.paragraphs(long).first?.style, .heading(3))
    }
}
#endif
