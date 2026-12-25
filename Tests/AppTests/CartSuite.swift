import Testing
@testable import App
@Test func halfPrice() { #expect(Cart(prices: [200]).total(discountPercent: 50) == 100) }
