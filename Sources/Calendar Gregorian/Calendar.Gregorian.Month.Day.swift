#if Gregorian
    public import Calendar
    extension Calendar.Gregorian.Month {

        public struct Day {
            public let rawValue: Int

            public init(_ value: Int, in month: Calendar.Gregorian.Month, year: Calendar.Gregorian.Year) throws(Calendar.Gregorian.Month.Day.Error) {
                let count = Calendar.Gregorian.daysInMonth(year, month)
                guard value >= 1, value <= count else {
                    throw .invalidDay(value, daysInMonth: count, year: year)
                }
                rawValue = value
            }
        }
    }

    extension Calendar.Gregorian.Month.Day {
        @_spi(Internal)
        public init(unchecked value: Int) { rawValue = value }

        public static func < (lhs: Self, rhs: Self) -> Bool { lhs.rawValue < rhs.rawValue }
        public static func == (lhs: Self, rhs: Int) -> Bool { lhs.rawValue == rhs }
        public static func == (lhs: Int, rhs: Self) -> Bool { lhs == rhs.rawValue }
    }

    extension Calendar.Gregorian.Month.Day: Sendable {}
    extension Calendar.Gregorian.Month.Day: Equatable {}
    extension Calendar.Gregorian.Month.Day: Hashable {}
    extension Calendar.Gregorian.Month.Day: Comparable {}
#endif
