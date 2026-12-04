#if Gregorian
    public import Calendar
    extension Calendar.Gregorian.Month {

        public struct Day {
            public let rawValue: Int

            public init<Value: BinaryInteger>(
                _ value: Value,
                in month: Calendar.Gregorian.Month,
                year: Calendar.Gregorian.Year
            ) throws(Calendar.Gregorian.Month.Day.Error) {
                let count = Calendar.Gregorian.count(of: month, in: year)
                guard let number = Int(exactly: value), number >= 1, number <= count else {
                    throw .invalidDay(Int(clamping: value), daysInMonth: count, year: year)
                }
                rawValue = number
            }
        }
    }

    extension Calendar.Gregorian.Month.Day {
        package init(unchecked value: Int) { rawValue = value }

        public static func < (lhs: Self, rhs: Self) -> Bool { lhs.rawValue < rhs.rawValue }
        public static func == <Value: BinaryInteger>(lhs: Self, rhs: Value) -> Bool { lhs.rawValue == rhs }
        public static func == <Value: BinaryInteger>(lhs: Value, rhs: Self) -> Bool { lhs == rhs.rawValue }
    }

    extension Calendar.Gregorian.Month.Day: Sendable {}
    extension Calendar.Gregorian.Month.Day: Equatable {}
    extension Calendar.Gregorian.Month.Day: Hashable {}
    extension Calendar.Gregorian.Month.Day: Comparable {}
#endif
