import Foundation
public struct Receipt {
  public var paidAt: Date
  public init(paidAt: Date) { self.paidAt = paidAt }
  public func day(in zone: TimeZone) -> String {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.dateFormat = "YYYY-MM-dd"
    formatter.timeZone = zone
    return formatter.string(from: paidAt)
  }
}
