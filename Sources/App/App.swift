public struct Cart {
  public var prices: [Int]
  public init(prices: [Int]) { self.prices = prices }
  public func total(discountPercent: Int) -> Int {
    let sum = prices.reduce(0, +)
    return sum - sum * discountPercent / 100
  }
}
