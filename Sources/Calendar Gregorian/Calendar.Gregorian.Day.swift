#if Gregorian
    public import Calendar
    public import Difference
    public import Tagged

    extension Calendar.Gregorian {

        public struct Day {
            public let offset: DayNumber.Offset

            public init(_ offset: DayNumber.Offset) { self.offset = offset }
        }
    }

    extension Calendar.Gregorian.Day {
        public init(_ days: Int) {
            self.init(DayNumber.Offset(Difference(days)))
        }

        public static var zero: Self { Self(0) }

        public static prefix func - (days: Self) -> Self {
            Self(DayNumber.Offset(-days.offset.underlying))
        }

        public static func + (lhs: Self, rhs: Self) throws(Difference.Error) -> Self {
            Self(DayNumber.Offset(try lhs.offset.underlying.add.exact(rhs.offset.underlying)))
        }
    }

    extension Calendar.Gregorian.Day: Equatable {}
    extension Calendar.Gregorian.Day: Hashable {}
    extension Calendar.Gregorian.Day: Sendable {}

    extension Calendar.Gregorian.Date {
        public static func + (lhs: Self, rhs: Calendar.Gregorian.Day) throws(Calendar.System<Self>.Error) -> Self {
            try Calendar.Gregorian.calendar().adding(days: rhs.offset, to: lhs)
        }

        public static func - (lhs: Self, rhs: Calendar.Gregorian.Day) throws(Calendar.System<Self>.Error) -> Self {
            try lhs + -rhs
        }

        public static func - (lhs: Self, rhs: Self) throws(Calendar.System<Self>.Error) -> Calendar.Gregorian.Day {
            Calendar.Gregorian.Day(try Calendar.Gregorian.calendar().distance(from: rhs, to: lhs))
        }
    }
#endif
