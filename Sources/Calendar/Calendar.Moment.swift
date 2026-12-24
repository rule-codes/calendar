import Product_Macro
public import Time

extension Calendar {
    @Memberwise
    public struct Moment<Date> {
        public let date: Date
        @Default(Time.Day.Hour.zero)
        public let hour: Time.Day.Hour
        @Default(Time.Hour.Minute.zero)
        public let minute: Time.Hour.Minute
        @Default(Time.Minute.Second.zero)
        public let second: Time.Minute.Second
        @Default(Time.Second.Millisecond.zero)
        public let millisecond: Time.Second.Millisecond
        @Default(Time.Millisecond.Microsecond.zero)
        public let microsecond: Time.Millisecond.Microsecond
        @Default(Time.Microsecond.Nanosecond.zero)
        public let nanosecond: Time.Microsecond.Nanosecond
    }
}

extension Calendar.Moment: Swift::Sendable where Date: Swift::Sendable {}

extension Calendar.Moment: Swift::Equatable where Date: Swift::Equatable {}

extension Calendar.Moment: Swift::Hashable where Date: Swift::Hashable {}

extension Calendar.Moment {
    public var totalNanoseconds: Int {
        Int(
            bitPattern: Time.nanoseconds(
                millisecond: millisecond,
                microsecond: microsecond,
                nanosecond: nanosecond
            )
        )
    }
}
