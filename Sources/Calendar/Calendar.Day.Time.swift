import Product_Macro
public import Time

extension Calendar.Day {
    @Memberwise
    public struct Time {
        public let hour: Time::Time.Day.Hour
        public let minute: Time::Time.Hour.Minute
        @Default(Time::Time.Minute.Second.zero)
        public let second: Time::Time.Minute.Second
        @Default(Time::Time.Second.Millisecond.zero)
        public let millisecond: Time::Time.Second.Millisecond
        @Default(Time::Time.Millisecond.Microsecond.zero)
        public let microsecond: Time::Time.Millisecond.Microsecond
        @Default(Time::Time.Microsecond.Nanosecond.zero)
        public let nanosecond: Time::Time.Microsecond.Nanosecond
    }
}

extension Calendar.Day.Time: Swift::Sendable {}

extension Calendar.Day.Time: Swift::Hashable {}

extension Calendar.Day.Time: Swift::Comparable {
    public static func < (lhs: Self, rhs: Self) -> Bool {
        (lhs.hour.value, lhs.minute.value, lhs.second.value, lhs.totalNanoseconds)
            < (rhs.hour.value, rhs.minute.value, rhs.second.value, rhs.totalNanoseconds)
    }
}

extension Calendar.Day.Time {
    public init<Date>(_ moment: Calendar.Moment<Date>) {
        self.init(
            hour: moment.hour,
            minute: moment.minute,
            second: moment.second,
            millisecond: moment.millisecond,
            microsecond: moment.microsecond,
            nanosecond: moment.nanosecond
        )
    }

    public func on<Date>(_ date: Date) -> Calendar.Moment<Date> {
        Calendar.Moment(
            date: date,
            hour: hour,
            minute: minute,
            second: second,
            millisecond: millisecond,
            microsecond: microsecond,
            nanosecond: nanosecond
        )
    }

    public var totalNanoseconds: Int {
        on(()).totalNanoseconds
    }
}
