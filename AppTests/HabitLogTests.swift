import XCTest
@testable import Habit

final class HabitLogTests: XCTestCase {
    private let cal = Calendar(identifier: .gregorian)

    private func day(_ s: String) -> Date {
        let f = DateFormatter()
        f.calendar = cal
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f.date(from: s)!
    }

    func testEncodeDecodeRoundTrip() {
        let e: Set<String> = ["2026-12-08|run", "2026-12-08|read"]
        XCTAssertEqual(HabitLog.decode(HabitLog.encode(e)), e)
        XCTAssertEqual(HabitLog.decode(""), [])
    }

    func testStreakCountsFullDaysAndSkipsUnfinishedToday() {
        let ids = ["run", "read"]
        var e = Set<String>()
        for d in ["2026-12-06", "2026-12-07"] { for id in ids { e.insert(d + "|" + id) } }
        e.insert("2026-12-08|run")
        XCTAssertEqual(HabitLog.streak(e, total: 2, today: day("2026-12-08"), calendar: cal), 2)
        e.insert("2026-12-08|read")
        XCTAssertEqual(HabitLog.streak(e, total: 2, today: day("2026-12-08"), calendar: cal), 3)
    }

    func testStreakIsZeroAfterAMissedDay() {
        let e: Set<String> = ["2026-12-05|run"]
        XCTAssertEqual(HabitLog.streak(e, total: 1, today: day("2026-12-08"), calendar: cal), 0)
    }

    func testLongestStreakFindsBestConsecutiveRun() {
        let ids = ["run", "read"]
        var e = Set<String>()
        for d in ["2026-12-01", "2026-12-02", "2026-12-03", "2026-12-05", "2026-12-07", "2026-12-08"] {
            for id in ids { e.insert(d + "|" + id) }
        }
        // Partial day between two full days should not bridge streaks.
        e.insert("2026-12-06|run")
        XCTAssertEqual(HabitLog.longestStreak(e, total: 2, calendar: cal), 3)
        XCTAssertEqual(HabitLog.longestStreak([], total: 2, calendar: cal), 0)
    }
}
