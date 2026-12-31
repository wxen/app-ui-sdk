// SPDX-License-Identifier: MIT
#if canImport(Darwin)
import AppUI
import XCTest

final class ReplyTableTests: XCTestCase {
    func testNumericTiesAndPrecision() throws {
        let large = String(repeating: "9", count: 40)
        let next = "1" + String(repeating: "0", count: 40)
        let values = ["0.01", "-12.3", "-0.0", "0", "", large, next, "0.0100", "-12.301", "-12.30",
                      "9007199254740993", "9007199254740992", "-0.0000000000000000000000001"]
        let index = try XCTUnwrap(ReplyTableIndex(header: ["ID", "Value"], rows: values.enumerated().map {
            [String($0.offset), $0.element]
        }))
        XCTAssertEqual(index.kinds, [.number, .number])
        XCTAssertEqual(index.indices(sortedBy: 1), [8, 1, 9, 12, 2, 3, 0, 7, 11, 10, 5, 6, 4])
        XCTAssertEqual(index.indices(sortedBy: 1, descending: true), [6, 5, 10, 11, 0, 7, 2, 3, 12, 1, 9, 8, 4])
        XCTAssertEqual(index.indices(), Array(values.indices))
        XCTAssertEqual(index.rows.map { $0[1] }, values)
    }

    func testClassifyTheWholeColumnBeforeFiltering() throws {
        for label in ["010", "+8", ".1", "5.", "-.8", "4.5.1", "5%", "3 MWh", "1e5", "1,200", "１２"] {
            let view = try XCTUnwrap(ReplyTableIndex(header: ["", "Value"],
                rows: [["Tokyo", "3"], ["Osaka", label], ["TOKYO", "10"], ["Kyoto", ""]]))
            XCTAssertEqual(view.kinds, [.text, .text])
            XCTAssertEqual(view.indices(matching: " tokYO ", sortedBy: 1), [2, 0])
            XCTAssertEqual(view.indices(matching: "toKYo", sortedBy: -1), [0, 2])
            XCTAssertTrue(view.indices(matching: "none").isEmpty)
        }
    }

    func testCalendarAndScalarOrder() throws {
        let table = try XCTUnwrap(ReplyTableIndex(header: ["Name","Day"], rows:
            [["😀", "2000-02-29"], ["\u{e000}", "0001-12-31"], ["é", "2024-02-29"],
             ["e\u{301}", "9999-12-31"], ["", ""]]))
        XCTAssertEqual(table.kinds, [.text, .date])
        XCTAssertEqual(table.indices(sortedBy: 1, descending: true), [3, 2, 0, 1, 4])
        XCTAssertEqual(table.indices(sortedBy: 0), [3, 2, 1, 0, 4])
        for value in ["1900-02-29", "2024-02-30", "2026-00-31", "2026-04-31", "0000-01-01", "5/2/26"] {
            let view = try XCTUnwrap(ReplyTableIndex(header: ["",""], rows: [["", value],["","2026-01-01"]]))
            XCTAssertEqual(view.kinds, [.text, .text])
        }
    }

    func testOnlyRenderedLabelsAndSourceOrder() throws {
        let raw = """
        | Place | Notes |
        | --- | --- |
        | [Shibuya](https://example.org/hidden) | **東京** |
        | Kyoto | `day 2` |
        """
        guard case .table(let table) = ReplyMarkdown.blocks(raw).first else { return XCTFail() }
        let visible = table.rows.map { row in row.map { String(ReplyMarkdown.inline($0).characters) } }
        let view = try XCTUnwrap(ReplyTableIndex(header: visible[0], rows: Array(visible.dropFirst())))
        XCTAssertTrue(view.indices(matching: "hidden").isEmpty)
        XCTAssertEqual(view.indices(matching: "渋谷"), [])
        XCTAssertEqual(view.indices(matching: "東京"), [0])
        XCTAssertEqual(view.indices(matching: "SHIBUYA"), [0])
        XCTAssertEqual(view.indices(sortedBy: 0), [1,0])
        XCTAssertEqual(table.source, raw)
    }

    func testShapeAndSizeLimits() {
        let row = ["X","Y"]
        XCTAssertNotNil(ReplyTableIndex(header: row, rows: Array(repeating: row, count: 127)))
        XCTAssertNil(ReplyTableIndex(header: row, rows: Array(repeating: row, count: 128)))
        XCTAssertNil(ReplyTableIndex(header: row, rows: [[String(repeating: "日", count: 90_000), ""]]))
        XCTAssertNil(ReplyTableIndex(header: row, rows: [[""]]))
        XCTAssertNil(ReplyTableIndex(header: row, rows: []))
    }
}
#endif
