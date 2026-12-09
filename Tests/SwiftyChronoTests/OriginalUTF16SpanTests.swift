import Foundation
import XCTest
import SwiftyChrono

/// Producer contract: `ParsedResult.index` and the UTF-16 length of
/// `ParsedResult.text` locate the exact matched slice of the original input,
/// in the same UTF-16 coordinates `NSRegularExpression` reports. Expected
/// locations are computed from the explicit prefix, never by searching the
/// input for a token.
final class OriginalUTF16SpanTests: XCTestCase {

    private let calendar = Calendar.current

    private var reference: Date {

        calendar.date(from: DateComponents(year: 2026, month: 11, day: 26, hour: 12))!

    }

    private func civil(day: Int, hour: Int = 12, minute: Int = 0) -> Date {

        calendar.date(from: DateComponents(year: 2026, month: 11, day: day, hour: hour, minute: minute))!

    }

    private func parse(_ text: String) -> [ParsedResult] {

        Chrono().parse(text: text, refDate: reference, languages: [.english])

    }

    /// Asserts each result's location, text and the original UTF-16 slice it names.
    private func assertSpans(
        _ results: [ParsedResult],
        in text: String,
        _ expected: [(location: Int, token: String)],
        file: StaticString = #filePath,
        line: UInt = #line
    ) {

        XCTAssertEqual(results.map(\.index), expected.map(\.location), "locations", file: file, line: line)
        XCTAssertEqual(results.map(\.text), expected.map(\.token), "texts", file: file, line: line)

        let original = text as NSString

        for (result, want) in zip(results, expected) {

            let length = result.text.utf16.count
            XCTAssertEqual(length, want.token.utf16.count, "UTF-16 length", file: file, line: line)

            guard result.index >= 0, result.index + length <= original.length else {

                XCTFail("range \(result.index)+\(length) exceeds UTF-16 length \(original.length)", file: file, line: line)
                continue

            }

            XCTAssertEqual(
                original.substring(with: NSRange(location: result.index, length: length)), want.token,
                "original slice", file: file, line: line
            )

        }

    }

    // MARK: - Initial search bound

    func testThaiPrefixedDateAtInputEndIsFound() {

        let prefix = "ประชุม "
        let text = prefix + "tomorrow"
        let results = parse(text)

        assertSpans(results, in: text, [(prefix.utf16.count, "tomorrow")])
        XCTAssertEqual(results.first?.start.date, civil(day: 27))

    }

    func testEmojiPrefixedDateAtInputEndIsFound() {

        let prefix = "🙂 "
        let text = prefix + "tomorrow"
        let results = parse(text)

        assertSpans(results, in: text, [(prefix.utf16.count, "tomorrow")])
        XCTAssertEqual(results.first?.start.date, civil(day: 27))

    }

    // MARK: - Advancing past a result

    func testEmojiAndDecomposedAccentBeforeRepeatedDateKeepBothOccurrences() {

        let prefix = "🙂 e\u{301} "
        let separator = ", "
        let text = prefix + "tomorrow" + separator + "tomorrow"
        let second = prefix.utf16.count + "tomorrow".utf16.count + separator.utf16.count

        assertSpans(parse(text), in: text, [(prefix.utf16.count, "tomorrow"), (second, "tomorrow")])

    }

    // MARK: - Leading-group trimming

    func testSupplementaryLeadingGroupIsTrimmedByItsUTF16Length() {

        let text = "🙂tomorrow"

        assertSpans(parse(text), in: text, [("🙂".utf16.count, "tomorrow")])

    }

    // MARK: - Previous-character guard

    func testTimeAfterSupplementaryPrefixAtInputEndIsFound() {

        let prefix = "🙂🙂🙂🙂🙂 "
        let text = prefix + "5pm"
        let results = parse(text)

        assertSpans(results, in: text, [(prefix.utf16.count, "5pm")])
        XCTAssertEqual(results.first?.start.date, civil(day: 26, hour: 17))

    }

    // MARK: - Refiners

    func testMergedDateAndTimeAfterEmojiKeepTheOriginalSpan() {

        let prefix = "🙂 e\u{301} "
        let token = "tomorrow at 5pm"
        let text = prefix + token
        let results = parse(text)

        assertSpans(results, in: text, [(prefix.utf16.count, token)])
        XCTAssertEqual(results.first?.start.date, civil(day: 27, hour: 17))

    }

    func testMergedRangeAfterEmojiKeepsTheOriginalSpan() {

        let prefix = "🙂 e\u{301} "
        let token = "Dec 10 - Dec 12"
        let text = prefix + token
        let results = parse(text)

        assertSpans(results, in: text, [(prefix.utf16.count, token)])
        XCTAssertEqual(results.first?.start.date, calendar.date(from: DateComponents(year: 2026, month: 12, day: 10, hour: 12)))
        XCTAssertEqual(results.first?.end?.date, calendar.date(from: DateComponents(year: 2026, month: 12, day: 12, hour: 12)))

    }

    func testTimezoneOffsetAfterEmojiExtendsTheOriginalSpan() {

        let prefix = "🙂 e\u{301} "
        let token = "tomorrow 5pm +0700"
        let text = prefix + token
        let results = parse(text)

        assertSpans(results, in: text, [(prefix.utf16.count, token)])
        XCTAssertEqual(results.first?.start.knownValues[.timeZoneOffset], 420)

    }

    // MARK: - ASCII controls

    func testASCIIControlsKeepTheirExistingSpans() {

        for (text, expected) in [
            ("tomorrow, tomorrow", [(0, "tomorrow"), (10, "tomorrow")]),
            ("tomorrow at 5pm", [(0, "tomorrow at 5pm")]),
            ("Dec 10 - Dec 12", [(0, "Dec 10 - Dec 12")]),
            ("tomorrow 5pm +0700", [(0, "tomorrow 5pm +0700")]),
            ("meet 5pm", [(5, "5pm")]),
        ] {

            assertSpans(parse(text), in: text, expected)

        }

    }

}
