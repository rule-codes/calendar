#if Gregorian
    public import Calendar
    public import Time

    extension Calendar {
        public enum Gregorian {}
    }

    extension Calendar.Gregorian {

        public static func isLeapYear(_ year: Calendar.Gregorian.Year) -> Bool {
            let y = Int(year)
            return (y % 4 == 0 && y % 100 != 0) || (y % 400 == 0)
        }

        public static func isLeapYear<Value: BinaryInteger>(_ year: Value) -> Bool {
            isLeapYear(Calendar.Gregorian.Year(year))
        }
    }

    extension Calendar.Gregorian {

        internal static let daysInCommonYearMonths = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]

        internal static let daysInLeapYearMonths = [31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]

        /// The number of days of each month of `year`, January first.
        public static func days(in year: Calendar.Gregorian.Year) -> [Int] {
            isLeapYear(year) ? daysInLeapYearMonths : daysInCommonYearMonths
        }

        @available(*, deprecated, message: "rewrite: days(in: $0)[Int($1) - 1]")
        public static func daysInMonth(_ year: Calendar.Gregorian.Year, _ month: Calendar.Gregorian.Month) -> Int {
            days(in: year)[Int(month) - 1]
        }

        @available(*, deprecated, message: "rewrite: days(in: Calendar.Gregorian.Year($0))")
        public static func daysInMonths(year: Int) -> [Int] {
            days(in: Calendar.Gregorian.Year(year))
        }

        internal static func count(of month: Calendar.Gregorian.Month, in year: Calendar.Gregorian.Year) -> Int {
            days(in: year)[Int(month) - 1]
        }
    }

    extension Calendar.Gregorian {
        public typealias Moment = Calendar.Moment<Calendar.Gregorian.Date>
        public typealias Epoch = Time.Epoch<Moment>

        @available(*, deprecated, renamed: "Calendar.Gregorian.Moment")
        public typealias DateTime = Calendar.Moment<Calendar.Gregorian.Date>

        public static func calendar() -> sending Calendar::Calendar.System<Date> {
            Calendar::Calendar.System(day: day, date: date)
        }
    }

    extension Calendar.Gregorian {

        public static func day(of date: Date) throws(Calendar::Calendar.System<Calendar.Gregorian.Date>.Encode.Error) -> Calendar.Day {
            let day = fixedDay(year: date.year, month: date.month, day: date.day)
            guard let rawValue = Int64(exactly: day) else { throw .unsupported }
            return Calendar.Day(rawValue: rawValue)
        }

        @available(*, deprecated, renamed: "day(of:)")
        public static func dayNumber(of date: Date) throws(Calendar::Calendar.System<Calendar.Gregorian.Date>.Encode.Error) -> Calendar.Day {
            try day(of: date)
        }

        public static func date(on day: Calendar.Day) throws(Calendar::Calendar.System<Calendar.Gregorian.Date>.Decode.Error) -> Date {

            let shifted = Int128(Int64(day)) + 305
            let era = floorDivide(shifted, by: 146_097)
            let dayOfEra = shifted - era * 146_097
            let yearOfEra = (dayOfEra - dayOfEra / 1460 + dayOfEra / 36_524 - dayOfEra / 146_096) / 365
            let year = yearOfEra + era * 400
            let dayOfYear = dayOfEra - (365 * yearOfEra + yearOfEra / 4 - yearOfEra / 100)
            let shiftedMonth = (5 * dayOfYear + 2) / 153
            let dateDay = dayOfYear - (153 * shiftedMonth + 2) / 5 + 1
            let month = shiftedMonth + (shiftedMonth < 10 ? 3 : -9)
            guard let dateYear = Int(exactly: year + (month <= 2 ? 1 : 0)) else {
                throw .unsupported(day)
            }

            let dateMonth = Month(unchecked: Int(month))
            do throws(Calendar.Gregorian.Month.Day.Error) {
                return try Date(year: Year(dateYear), month: dateMonth, day: Int(dateDay))
            } catch {
                throw .unsupported(day)
            }
        }

        static func fixedDay(year: Year, month: Month, day: Month.Day) -> Int128 {
            let year = Int128(Int(year)) - (Int(month) <= 2 ? 1 : 0)
            let era = floorDivide(year, by: 400)
            let yearOfEra = year - era * 400
            let month = Int128(Int(month)) + (Int(month) > 2 ? -3 : 9)
            let dayOfYear = (153 * month + 2) / 5 + Int128(Int(day)) - 1
            let dayOfEra = yearOfEra * 365 + yearOfEra / 4 - yearOfEra / 100 + dayOfYear
            return era * 146_097 + dayOfEra - 305
        }

        private static func floorDivide(_ value: Int128, by divisor: Int128) -> Int128 {
            let quotient = value / divisor
            return value % divisor < 0 ? quotient - 1 : quotient
        }
    }
#endif
