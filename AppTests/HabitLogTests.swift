import XCTest
@testable import BoxDemo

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

    private var week: [Date] {
        ["2026-12-06", "2026-12-07", "2026-12-08", "2026-12-09", "2026-12-10", "2026-12-11", "2026-12-12"].map(day)
    }

    func testWeekPercentIgnoresUnfinishedTodayAndFutureDays() {
        // Sun done 2/2, Mon done 1/2, today (Tue) 1/2 so far.
        let e: Set<String> = ["2026-12-06|run", "2026-12-06|read", "2026-12-07|run", "2026-12-08|run"]
        let noon = day("2026-12-08").addingTimeInterval(12 * 3600)
        XCTAssertEqual(HabitLog.weekPercent(e, total: 2, weekDays: week, today: noon, calendar: cal), 75)
    }

    func testWeekPercentCountsTodayOnceClosed() {
        let e: Set<String> = ["2026-12-06|run", "2026-12-06|read", "2026-12-07|run", "2026-12-08|run", "2026-12-08|read"]
        let noon = day("2026-12-08").addingTimeInterval(12 * 3600)
        XCTAssertEqual(HabitLog.weekPercent(e, total: 2, weekDays: week, today: noon, calendar: cal), 83)
    }

    func testWeekPercentIsZeroOnFirstDayBeforeClosing() {
        let e: Set<String> = ["2026-12-06|run"]
        XCTAssertEqual(HabitLog.weekPercent(e, total: 2, weekDays: week, today: day("2026-12-06"), calendar: cal), 0)
    }
}
