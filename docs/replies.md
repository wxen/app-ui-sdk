# Native reply text

Use the Apple platforms supported by AppUI. The input stays in the app. These functions take values, perform no I/O, start no audio and retain no chat records.

## During generation

A stream can pause or split anywhere. Boundary metadata distinguishes a new paragraph from the middle of a sentence. For example, a line fragment beginning with a hash is ordinary prose if it follows a word on the same physical line.

```swift
import AppUI
import SwiftUI

let earlier = "Search for "
let incoming = "# tag\n### Details\nCheck the original."
let boundary = ReplyMarkdown.Seam.after(earlier, next: incoming)
let rows = ReplyMarkdown.paragraphs(incoming, streaming: true, seam: boundary)
assert(rows.map(\.style) == [.body, .heading(3), .body])
let sample = ReplyTypography.display(rows[0].text, size: 17, design: .default)
```

For a first fragment, omit the boundary. The host owns the growing tail, code-fence state, gesture handling and selection. A heading ends at a physical line break. Body text keeps its normal weight even when no blank line follows the heading. Only the caller knows the actual point size and selected typeface. Supply these to the display function for each row.

## Text weight and list structure

A theme contains an optional JSON key named `replyEmphasis`. A missing or unknown value resolves to `subtle`. Explicit choices survive a theme round trip. Supply the selected value for inline text in paragraphs, list items and ordinary table cells. Keep a separate heading and column-header style.

```swift
let theme = ChatTheme(replyEmphasis: .subtle)
let excerpt = ReplyTypography.display("Review **one** detail.", size: 17,
                                      design: theme.design, emphasis: theme.replyEmphasis)
```

| Value | In-text appearance |
| --- | --- |
| `standard` | Semibold. The three-argument display call retains this behavior for compatibility. |
| `subtle` | Medium weight. |
| `plain` | Inherit the body font. Only the strong intent on the displayed copy is cleared. |

The host sets structural headings independently. A font family may have fewer distinct weights. Link destinations, underlines, code, italics, message text and speech remain independent of the selected weight.

For an item, use `paragraph.listDepth` to inset the complete row. Depths 0, 1 and 2 denote the root, its children and grandchildren. Marker text retains the item's number. A two- to four-space increase relative to the current marker can introduce a child. A blank line and four spaces can instead introduce a literal block. Very deep indentation is bounded or shown literally. At a streaming boundary that starts a new physical line, the absence of a previous marker can leave the exact depth uncertain until the reply settles.

## Completed replies

1. Split the original reply with `ReplyMarkdown.fenced(_:)`. Odd entries contain a language line followed by literal code. Display the payload as code, preserving its operators.
2. Pass each prose entry to `blocks(_:)`. Each table supplies the original source, column alignment, header and body cells. Render a cell with `inline(_:)` or `ReplyTypography.display(_:size:design:)`. Only activate a link through the host's own destination handling.
3. For table accessibility, use `spokenValue(_:under:)` to retain the cell's own links while adding its column label once. Use `spoken(_:under:)` for a string label.
4. Pass each remaining prose block through `paragraphs(_:streaming:seam:)`. Distinguish body text, headings, list items and literal fallback. Preserve the original source for editing, exact copy, replay and export.

## Plain-text selection

Use `ReplyMarkdown.plainText(_:)` for one read-only text surface. It preserves paragraph breaks, nested indentation and list markers, keeps code literal, separates table cells with tabs and includes visible link labels. Keep the original source available in a separate view. Reset the selected range when changing representations. Source offsets are not valid offsets in the projection.

## Local reading

```swift
let markdown = "### Next step\n- Check **two** [records](https://example.org/doc)."
let words = ReplyMarkdown.readingText(markdown)
assert(words == "Next step\nCheck two records.")
```

A readable link label replaces its Markdown destination. Inline code remains visible. Fenced code retains its literal payload. Ordered list numbers remain in place. Tabs separate table cells, and newlines separate rows. Call the function away from the UI thread for long messages, then check that the selected message is still current before starting local speech. Keep local-only notices and provider request budgets in the host.

## Inspect a table

Open a separate table view from a completed reply. Supply only the characters already displayed in the cells. This keeps link destinations and Markdown commands out of search results.

```swift
func visibleRows(_ table: ReplyMarkdown.Table, search: String) -> [[String]] {
    let text = table.rows.map { row in
        row.map { String(ReplyMarkdown.inline($0).characters) }
    }
    guard let first = text.first,
          let index = ReplyTableIndex(header: first, rows: Array(text.dropFirst())) else { return [] }
    return index.indices(matching: search, sortedBy: 1).map { index.rows[$0] }
}
```

Build the index once when the user opens the table. Keep it local to the view. Pass no sort column to restore the original order while retaining the filter. A returned index is zero-based and excludes the header. A query matches a substring in any visible cell after trimming the query and lowercasing both sides.

A column keeps its type throughout filtering. The full column must contain at least one nonempty value and every nonempty value must qualify. Numeric columns allow a leading minus and decimal digits with an optional decimal fraction. Sorting compares the original digits without floating-point conversion. An identifier with a leading zero, an exponent, a unit or a thousands separator keeps the column in text mode. Dates require a valid calendar date from year 0001 to 9999 in YYYY-MM-DD form. Text sorts by Unicode scalar value. Empty cells come last in both directions. Ties keep their original order.

The index accepts 2 to 16 columns and at least one data row. Headers count toward the 256-cell and 262,144 UTF-8 byte limits. Uneven or oversized input returns nil. Always keep the original reply for copy, speech, export and model history.

## Show a quotation

A paragraph with `quoted` set represents a single explicitly marked quotation line. Draw the indication beside its text. Selection and speech use the visible words. Unspaced comparisons, isolated quantities, literal code and mid-line streaming fragments keep their operators. A quoted sentence starting with a four-digit year and 年 can retain its quotation formatting when it ends in sentence punctuation.

## Limits

The package targets common chat replies. Ambiguous input such as an unspaced product inside ordinary emphasis may display literally. Special formatting may settle when the complete paragraph arrives. It does not evaluate code, resolve citations or render equations.

A prose fragment falls back to literal text above 12,000 UTF-8 bytes while streaming or 65,536 bytes when complete. A large number of individual lines and blocks also triggers a literal tail. Table detection is bounded by input, line and cell counts. Reading text falls back to the original string above 65,536 UTF-8 bytes. An empty link label or empty code block can yield no spoken text. Skip local playback if the returned string is empty. Use the returned text only within the intended local display or reading boundary. This formatting operation is not a redaction mechanism.
