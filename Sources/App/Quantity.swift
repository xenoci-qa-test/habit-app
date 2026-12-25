public struct Quantity {
  public private(set) var value: Int
  public init(_ value: Int) { self.value = value }
  public mutating func decrease() { value -= 1 }
}
