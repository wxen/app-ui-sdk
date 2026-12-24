import XCTest
@testable import AppUI
final class ThemeTests: XCTestCase {
    func testRoundTrip() throws {
        let theme = ChatTheme(appearance:.dark,typeface:.serif,radius:12)
        XCTAssertEqual(theme, try JSONDecoder().decode(ChatTheme.self,from:JSONEncoder().encode(theme)))
    }
    func testClamp() throws {
        var theme = try JSONDecoder().decode(ChatTheme.self,from:Data(#"{"textSize":2000,"radius":-8}"#.utf8))
        XCTAssertEqual(theme.textSize,26)
        XCTAssertEqual(theme.radius,4)
        theme.contentWidth = .nan
        XCTAssertEqual(theme.contentWidth,500)
    }
    func testInvalid() {
        for value in ["", "#BAD", "#00FFFF00","zzzzzz"," 77ffff","-00001","https://example.org"] {
            XCTAssertNil(Ink(hex:value))
        }
        XCTAssertEqual(Ink(hex:"00ffaa")?.hex,"#00FFAA")
    }
    func testContrast() {
        for v in stride(from: UInt32(0), to: UInt32(0xffffff), by: 997) {
            let color = Ink(v)
            XCTAssertGreaterThanOrEqual(color.contrast(with:color.foreground),4.5)
        }
    }
}
