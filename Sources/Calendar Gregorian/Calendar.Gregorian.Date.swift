#if Gregorian
    public import Calendar
    internal import Difference
    internal import Magnitude
    internal import Tagged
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

        init(unchecked year: Calendar.Gregorian.Year, month: Calendar.Gregorian.Month, day: Calendar.Gregorian.Month.Day) {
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
            try self + Calendar.Gregorian.Day(Calendar.Day.Offset(exactly: 7 - Self.days(from: weekday, to: self.weekday)))
        }

        func shifted(by months: Int128) throws(Calendar.System<Self>.Error) -> Self {
            let (index, overflow) = monthIndex.addingReportingOverflow(months)
            guard !overflow else { throw .arithmetic(.overflow) }
            let quotient = index / 12 - (index % 12 < 0 ? 1 : 0)
            guard let rawYear = Int(exactly: quotient) else { throw .arithmetic(.overflow) }
            let target = Calendar.Gregorian.Year(rawValue: rawYear)
            let targetMonth = Calendar.Gregorian.Month(afterJanuary: Int(truncatingIfNeeded: index % 12))
            return Self(
                unchecked: target,
                month: targetMonth,
                day: Calendar.Gregorian.Month.Day(unchecked: Swift::min(Int(day), Calendar.Gregorian.count(of: targetMonth, in: target)))
            )
        }

        var monthIndex: Int128 {
            Int128(Int(year)) * 12 + Int128(Int(month)) - 1
        }

        static func days(from first: Calendar.Gregorian.Week.Day, to last: Calendar.Gregorian.Week.Day) -> Int {
            (number(of: last) &- number(of: first) &+ 7) % 7
        }

        static func number(of weekday: Calendar.Gregorian.Week.Day) -> Int {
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
            guard let seconds = Int64(exactly: Calendar.Gregorian.Conversion.midnight(year: year, month: month, day: day)) else {
                throw .overflow
            }
            do throws(Time.Instant.Error) {
                return try rule.first(at: Time.Instant(secondsSinceUnixEpoch: seconds))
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
            let start = try start(in: rule)
            let end = try next.start(in: rule)
            guard start <= end else { throw .unordered }
            return start..<end
        }
    }

    extension Calendar.Gregorian.Date {

        public func months(
            to end: Self
        ) throws(Calendar.System<Self>.Error) -> (months: Int, days: Calendar.Gregorian.Day) {
            let months = try whole(monthsTo: end)
            return (months, try end - shifted(by: Int128(months)))
        }

        public func years(
            to end: Self
        ) throws(Calendar.System<Self>.Error) -> (years: Int, days: Calendar.Gregorian.Day) {
            let years = try whole(monthsTo: end) / 12
            return (years, try end - shifted(by: Int128(years) * 12))
        }

        private func whole(monthsTo end: Self) throws(Calendar.System<Self>.Error) -> Int {
            var months = end.monthIndex - monthIndex
            let landing = try shifted(by: months)
            if self <= end, end < landing { months -= 1 }
            if end < self, landing < end { months += 1 }
            guard let result = Int(exactly: months) else { throw .arithmetic(.overflow) }
            return result
        }
    }

    extension Calendar.Gregorian.Date {

        public func start(of unit: Calendar.Gregorian.Unit) throws(Calendar.System<Self>.Error) -> Self {
            switch unit {
            case .hour, .day:
                return self

            case .week(let first):
                return try self - Calendar.Gregorian.Day(Calendar.Day.Offset(exactly: Self.days(from: first, to: weekday)))

            case .month:
                return firstOfMonth

            case .quarter:
                let month: Calendar.Gregorian.Month =
                    switch Int(month) {
                    case ...3: .january
                    case ...6: .april
                    case ...9: .july
                    default: .october
                    }
                return Calendar.Gregorian.Year.Month(year: year, month: month).first

            case .year:
                return Calendar.Gregorian.Year.Month(year: year, month: .january).first
            }
        }

        public func rounded(to unit: Calendar.Gregorian.Unit) throws(Calendar.System<Self>.Error) -> Self {
            switch unit {
            case .hour, .day:
                return self

            case .week, .month, .quarter, .year:
                let lower = try start(of: unit)
                let upper = try lower.following(unit)
                let system = Calendar.Gregorian.calendar()
                let passed = try system.distance(from: lower, to: self)
                let left = try system.distance(from: self, to: upper)
                return passed.underlying.magnitude < left.underlying.magnitude ? lower : upper
            }
        }

        func following(_ unit: Calendar.Gregorian.Unit) throws(Calendar.System<Self>.Error) -> Self {
            switch unit {
            case .hour, .day: try self + Calendar.Gregorian.Day(1)
            case .week: try self + Calendar.Gregorian.Day(7)
            case .month: try adding(months: 1)
            case .quarter: try adding(months: 3)
            case .year: try adding(years: 1)
            }
        }
    }
#endif
