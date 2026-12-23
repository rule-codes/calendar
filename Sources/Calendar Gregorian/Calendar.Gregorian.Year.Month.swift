#if Gregorian
    public import Calendar

    extension Calendar.Gregorian.Year {

        public struct Month {
            public let year: Calendar.Gregorian.Year
            public let month: Calendar.Gregorian.Month

            public init(year: Calendar.Gregorian.Year, month: Calendar.Gregorian.Month) {
                self.year = year
                self.month = month
            }
        }
    }

    extension Calendar.Gregorian.Year.Month {

        public init(_ date: Calendar.Gregorian.Date) {
            self.init(year: date.year, month: date.month)
        }

        public var count: Int {
            Calendar.Gregorian.count(of: month, in: year)
        }

        public var first: Calendar.Gregorian.Date {
            Calendar.Gregorian.Date(unchecked: year, month: month, day: Calendar.Gregorian.Month.Day(unchecked: 1))
        }

        public var last: Calendar.Gregorian.Date {
            Calendar.Gregorian.Date(unchecked: year, month: month, day: Calendar.Gregorian.Month.Day(unchecked: count))
        }

        public func adding(months: some BinaryInteger) throws(Calendar.System<Calendar.Gregorian.Date>.Error) -> Self {
            Self(try first.adding(months: months))
        }

        public static func < (lhs: Self, rhs: Self) -> Bool {
            lhs.first < rhs.first
        }
    }

    extension Calendar.Gregorian.Year.Month: Sendable {}
    extension Calendar.Gregorian.Year.Month: Equatable {}
    extension Calendar.Gregorian.Year.Month: Hashable {}
    extension Calendar.Gregorian.Year.Month: Comparable {}
#endif
