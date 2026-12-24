public import Time

extension Calendar.Day {
    public struct Time {
        public let hour: Time::Time.Day.Hour
        public let minute: Time::Time.Hour.Minute
        public let second: Time::Time.Minute.Second
        public let millisecond: Time::Time.Second.Millisecond
        public let microsecond: Time::Time.Millisecond.Microsecond
        public let nanosecond: Time::Time.Microsecond.Nanosecond

        public init(
            hour: Time::Time.Day.Hour,
            minute: Time::Time.Hour.Minute,
            second: Time::Time.Minute.Second = .zero,
            millisecond: Time::Time.Second.Millisecond = .zero,
            microsecond: Time::Time.Millisecond.Microsecond = .zero,
            nanosecond: Time::Time.Microsecond.Nanosecond = .zero
        ) {
            self.hour = hour
            self.minute = minute
            self.second = second
            self.millisecond = millisecond
            self.microsecond = microsecond
            self.nanosecond = nanosecond
        }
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
