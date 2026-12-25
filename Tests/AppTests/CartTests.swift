import XCTest
@testable import App
final class CartTests: XCTestCase {
  func testTotalWithoutDiscount() { XCTAssertEqual(Cart(prices: [300, 700]).total(discountPercent: 0), 1000) }
  func testTotalWithDiscount() { XCTAssertEqual(Cart(prices: [300, 700]).total(discountPercent: 20), 800) }
}
