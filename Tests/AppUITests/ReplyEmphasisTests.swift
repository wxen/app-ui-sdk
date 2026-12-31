// SPDX-License-Identifier: MIT
#if canImport(SwiftUI) && canImport(Darwin)
import AppUI
import SwiftUI
import XCTest

final class ReplyEmphasisTests: XCTestCase {
    private typealias Link = AttributeScopes.FoundationAttributes.LinkAttribute
    private typealias Intent = AttributeScopes.FoundationAttributes.InlinePresentationIntentAttribute
    private typealias Underline = AttributeScopes.SwiftUIAttributes.UnderlineStyleAttribute
    private typealias Typeface = AttributeScopes.SwiftUIAttributes.FontAttribute

    func testExistingThemesAndUnknownValues() throws {
        for json in [#"{}"#, #"{"replyEmphasis":null}"#, #"{"replyEmphasis":"loud"}"#, #"{"replyEmphasis":7}"#] {
            XCTAssertEqual(try JSONDecoder().decode(ChatTheme.self, from: Data(json.utf8)).replyEmphasis, .subtle)
        }
        for mode in ReplyEmphasis.allCases {
            let theme = ChatTheme(typeface: .serif, accent: Ink(0), textSize: 18, replyEmphasis: mode)
            let encoded = try JSONEncoder().encode(theme)
            XCTAssertEqual(try JSONDecoder().decode(ChatTheme.self, from: encoded), theme)
        }
    }

    func testVisualOnlyEmphasis() {
        let source = "试试**「纸张」**和**[记录](https://example.org/review)**。\n长**2 + 宽**2 和 \u{60}**code**\u{60}"
        let original = ReplyMarkdown.inline(source)
        let expected = String(original.characters)
        XCTAssertTrue(expected.contains("长**2 + 宽**2"))
        XCTAssertEqual(original.runs.compactMap { $0[Link.self] }.count, 1)
        for mode in ReplyEmphasis.allCases {
            let result = ReplyTypography.display(source, size: 19, design: .rounded, emphasis: mode)
            XCTAssertEqual(String(result.characters), expected)
            XCTAssertEqual(result.runs.compactMap { $0[Link.self] }, original.runs.compactMap { $0[Link.self] })
            var got = ""
            for run in result.runs {
                XCTAssertEqual(run[Underline.self] != nil, run[Link.self] != nil)
                if run[Intent.self]?.contains(.stronglyEmphasized) == true {
                    got += String(result[run.range].characters)
                    let weight: Font.Weight = mode == .subtle ? .medium : .semibold
                    XCTAssertEqual(run[Typeface.self], .system(size: 19, weight: weight, design: .rounded))
                } else {
                    XCTAssertNil(run[Typeface.self])
                }
            }
            XCTAssertEqual(got, mode == .plain ? "" : "「纸张」记录")
            XCTAssertTrue(result.runs.contains { $0[Intent.self]?.contains(.code) == true })
            XCTAssertEqual(ReplyMarkdown.inline(source), original)
        }
        let mixed = "***Both*** and **~~past~~**"
        let less = ReplyTypography.display(mixed, size: 18, design: .default, emphasis: .plain)
        XCTAssertFalse(less.runs.contains { $0[Intent.self]?.contains(.stronglyEmphasized) == true })
        XCTAssertTrue(less.runs.contains { $0[Intent.self]?.contains(.emphasized) == true })
        XCTAssertTrue(less.runs.contains { $0[Intent.self]?.contains(.strikethrough) == true })
        let code = ReplyTypography.display("**\u{60}2**3\u{60}**", size: 18, design: .default, emphasis: .plain)
        XCTAssertEqual(String(code.characters), "2**3")
        XCTAssertTrue(code.runs.contains { $0[Intent.self]?.contains(.code) == true })
        XCTAssertFalse(code.runs.contains { $0[Intent.self]?.contains(.stronglyEmphasized) == true })
    }
}
#endif
