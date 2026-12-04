#if Gregorian
    public import Calendar
    public import Time

    extension Calendar.Gregorian {

        public struct Date {
            public let year: Calendar.Gregorian.Year
            public let month: Calendar.Gregorian.Month
            public let day: Calendar.Gregorian.Month.Day

            public init(
                year: Calendar.Gregorian.Year,
                month: Calendar.Gregorian.Month,
                day: some BinaryInteger
            ) throws(Calendar.Gregorian.Month.Day.Error) {
                self.year = year
                self.month = month
                self.day = try Calendar.Gregorian.Month.Day(day, in: month, year: year)
            }

        }
    }

    extension Calendar.Gregorian.Date {
        public static func < (lhs: Self, rhs: Self) -> Bool {
            if lhs.year != rhs.year { return lhs.year < rhs.year }
            if lhs.month != rhs.month { return lhs.month < rhs.month }
            return lhs.day < rhs.day
        }

        public var weekday: Calendar.Gregorian.Week.Day {
            Calendar.Gregorian.Week.Day(year: year, month: month, day: day)
        }
    }

    extension Calendar.Gregorian.Date: Sendable {}
    extension Calendar.Gregorian.Date: Equatable {}
    extension Calendar.Gregorian.Date: Hashable {}
    extension Calendar.Gregorian.Date: Comparable {}

    extension Calendar.Gregorian.Date {
        public init(
            year: Calendar.Gregorian.Year,
            month: Calendar.Gregorian.Month,
            day: Calendar.Gregorian.Month.Day
        ) throws(Calendar.Gregorian.Month.Day.Error) {
            try self.init(year: year, month: month, day: day.rawValue)
        }

        @_spi(Internal)
        public init(unchecked year: Calendar.Gregorian.Year, month: Calendar.Gregorian.Month, day: Calendar.Gregorian.Month.Day) {
            self.year = year
            self.month = month
            self.day = day
        }
    }

    extension Calendar.Gregorian.Date {

        public func adding(months: some BinaryInteger) throws(Calendar.System<Self>.Error) -> Self {
            guard let months = Int128(exactly: months) else { throw .arithmetic(.overflow) }
            return try shifted(by: months)
        }

        public func adding(years: some BinaryInteger) throws(Calendar.System<Self>.Error) -> Self {
            guard let years = Int128(exactly: years) else { throw .arithmetic(.overflow) }
            let (months, overflow) = years.multipliedReportingOverflow(by: 12)
            guard !overflow else { throw .arithmetic(.overflow) }
            return try shifted(by: months)
        }

        public var firstOfMonth: Self {
            Self(unchecked: year, month: month, day: Calendar.Gregorian.Month.Day(unchecked: 1))
        }

        public func next(_ weekday: Calendar.Gregorian.Week.Day) throws(Calendar.System<Self>.Error) -> Self {
            try self + Calendar.Gregorian.Day((Self.number(of: weekday) - Self.number(of: self.weekday) + 6) % 7 + 1)
        }

        private func shifted(by months: Int128) throws(Calendar.System<Self>.Error) -> Self {
            let index = Int128(Int(year)) * 12 + Int128(Int(month) - 1) + months
            let quotient = index / 12 - (index % 12 < 0 ? 1 : 0)
            guard let rawYear = Int(exactly: quotient) else { throw .arithmetic(.overflow) }
            let target = Calendar.Gregorian.Year(rawYear)
            let targetMonth = Calendar.Gregorian.Month(unchecked: Int(index - quotient * 12) + 1)
            return Self(
                unchecked: target,
                month: targetMonth,
                day: Calendar.Gregorian.Month.Day(unchecked: Swift::min(Int(day), Calendar.Gregorian.count(of: targetMonth, in: target)))
            )
        }

        private static func number(of weekday: Calendar.Gregorian.Week.Day) -> Int {
            switch weekday {
            case .sunday: 0
            case .monday: 1
            case .tuesday: 2
            case .wednesday: 3
            case .thursday: 4
            case .friday: 5
            case .saturday: 6
            }
        }
    }

    extension Calendar.Gregorian.Date {

        public static func today(
            in rule: Time.Zone.Rule,
            at instant: Time.Instant
        ) throws(Calendar.Gregorian.Conversion.Error) -> Self {
            try instant.gregorian(in: rule).date
        }

        public func start(in rule: Time.Zone.Rule) throws(Calendar.Gregorian.Conversion.Error) -> Time.Instant {
            let days = Calendar.Gregorian.fixedDay(year: year, month: month, day: day) - Calendar.Gregorian.Conversion.unixEpochDay
            guard let seconds = Int64(exactly: days * Int128(Time.Conversion.secondsPerDay)) else {
                throw .overflow
            }
            do throws(Time.Instant.Error) {
                return try rule.instant(
                    local: Time.Instant(secondsSinceUnixEpoch: seconds),
                    ambiguous: .earlier,
                    skipped: .later
                )
            } catch {
                throw .overflow
            }
        }

        public func instants(in rule: Time.Zone.Rule) throws(Calendar.Gregorian.Conversion.Error) -> Range<Time.Instant> {
            let next: Self
            do throws(Calendar.System<Self>.Error) {
                next = try self + Calendar.Gregorian.Day(1)
            } catch {
                throw .overflow
            }
            return try start(in: rule)..<next.start(in: rule)
        }
    }
#endif
