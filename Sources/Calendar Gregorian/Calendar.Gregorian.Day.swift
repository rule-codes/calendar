#if Gregorian
    public import Calendar
    internal import Difference
    public import Tagged

    extension Calendar.Gregorian {

        public struct Day {
            public let offset: Calendar.Day.Offset

            public init(_ offset: Calendar.Day.Offset) { self.offset = offset }
        }
    }

    extension Calendar.Gregorian.Day: ExpressibleByIntegerLiteral {
        public init(integerLiteral days: Int) {
            self.init(Calendar.Day.Offset(exactly: days))
        }
    }

    extension Calendar.Gregorian.Day {
        public static prefix func - (days: Self) -> Self {
            Self(Calendar.Day.Offset(-days.offset.underlying))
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
