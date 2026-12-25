public struct Quantity {
  public private(set) var value: Int
  public init(_ value: Int) { self.value = value }
  public mutating func decrease() { if value > 0 { value -= 1 } }
}
