import XCTest
@testable import App
final class ReceiptTests: XCTestCase {
  func testDayAtTheEndOfTheYear() {
    let paidAt = Date(timeIntervalSince1970: 1_798_632_000)
    XCTAssertEqual(Receipt(paidAt: paidAt).day(in: TimeZone(identifier: "UTC")!), "2026-12-30")
  }
}
