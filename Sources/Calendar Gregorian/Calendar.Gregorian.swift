#if Gregorian
    public import Calendar

    extension Calendar {
        public enum Gregorian {}
    }

    extension Calendar.Gregorian {

        public static func isLeapYear(_ year: Calendar.Gregorian.Year) -> Bool {
            let y = Int(year)
            return (y % 4 == 0 && y % 100 != 0) || (y % 400 == 0)
        }
    }

    extension Calendar.Gregorian {

        internal static let daysInCommonYearMonths = (0..<12).map { count(of: Month(afterJanuary: $0), isLeap: false) }

        internal static let daysInLeapYearMonths = (0..<12).map { count(of: Month(afterJanuary: $0), isLeap: true) }

        public static func days(in year: Calendar.Gregorian.Year) -> [Int] {
            isLeapYear(year) ? daysInLeapYearMonths : daysInCommonYearMonths
        }

        internal static func count(of month: Calendar.Gregorian.Month, in year: Calendar.Gregorian.Year) -> Int {
            count(of: month, isLeap: isLeapYear(year))
        }

        private static func count(of month: Calendar.Gregorian.Month, isLeap: Bool) -> Int {
            switch Int(month) {
            case 2: isLeap ? 29 : 28
            case 4, 6, 9, 11: 30
            default: 31
            }
        }
    }

    extension Calendar.Gregorian {
        public typealias Moment = Calendar.Moment<Calendar.Gregorian.Date>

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

        public static func date(on day: Calendar.Day) throws(Calendar::Calendar.System<Calendar.Gregorian.Date>.Decode.Error) -> Date {
            let (number, month, dayOfMonth) = components(on: day)
            guard let year = Int(exactly: number) else { throw .unsupported(day) }
            return Date(unchecked: Year(rawValue: year), month: month, day: dayOfMonth)
        }

        static func components(on day: Calendar.Day) -> (year: Int128, month: Month, day: Month.Day) {
            let shifted = Int128(Int64(day)) + 305
            let era = floorDivide(shifted, by: 146_097)
            let dayOfEra = shifted - era * 146_097
            let yearOfEra = (dayOfEra - dayOfEra / 1460 + dayOfEra / 36_524 - dayOfEra / 146_096) / 365
            let year = yearOfEra + era * 400
            let dayOfYear = dayOfEra - (365 * yearOfEra + yearOfEra / 4 - yearOfEra / 100)
            let shiftedMonth = (5 * dayOfYear + 2) / 153
            let dateDay = dayOfYear - (153 * shiftedMonth + 2) / 5 + 1
            return (
                year + (shiftedMonth < 10 ? 0 : 1),
                Month(afterJanuary: Int(truncatingIfNeeded: shiftedMonth) &+ 2),
                Month.Day(unchecked: Int(truncatingIfNeeded: dateDay))
            )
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
