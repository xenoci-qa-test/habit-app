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

    private var week: [Date] { (7...13).map { day(String(format: "2026-12-%02d", $0)) } }

    func testWeekPercentLeavesOutUnfinishedToday() {
        // Mon 12-07 fully done, today (Tue 12-08) half done: today is left out.
        let e: Set<String> = ["2026-12-07|run", "2026-12-07|read", "2026-12-08|run"]
        XCTAssertEqual(HabitLog.weekPercent(e, week: week, total: 2, today: day("2026-12-08").addingTimeInterval(3600), calendar: cal), 100)
    }

    func testWeekPercentCountsTodayOnceClosed() {
        // Mon 12-07 half done, today fully done: 3 of 4.
        let e: Set<String> = ["2026-12-07|run", "2026-12-08|run", "2026-12-08|read"]
        XCTAssertEqual(HabitLog.weekPercent(e, week: week, total: 2, today: day("2026-12-08").addingTimeInterval(3600), calendar: cal), 75)
    }

    func testWeekPercentIsZeroOnAnOpenFirstDay() {
        let e: Set<String> = ["2026-12-07|run"]
        XCTAssertEqual(HabitLog.weekPercent(e, week: week, total: 2, today: day("2026-12-07").addingTimeInterval(3600), calendar: cal), 0)
    }
}
