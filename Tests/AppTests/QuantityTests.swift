import XCTest
@testable import App
final class QuantityTests: XCTestCase {
  func testQuantityStopsAtZero() {
    var quantity = Quantity(0)
    quantity.decrease()
    XCTAssertEqual(quantity.value, 0)
  }
}
