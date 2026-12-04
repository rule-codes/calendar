#if Gregorian
    public import Calendar
    public import Time

    extension Calendar {
        public enum Gregorian {}
    }

    extension Calendar.Gregorian {

        public static func isLeapYear(_ year: Calendar.Gregorian.Year) -> Bool {
            let y = year.rawValue
            return (y % 4 == 0 && y % 100 != 0) || (y % 400 == 0)
        }

        public static func isLeapYear(_ year: Int) -> Bool {
            isLeapYear(Calendar.Gregorian.Year(year))
        }
    }

    extension Calendar.Gregorian {

        internal static let daysInCommonYearMonths = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]

        internal static let daysInLeapYearMonths = [31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]

        public static func daysInMonth(_ year: Calendar.Gregorian.Year, _ month: Calendar.Gregorian.Month) -> Int {
            let monthArray = isLeapYear(year) ? daysInLeapYearMonths : daysInCommonYearMonths

            return monthArray[month.rawValue - 1]
        }

        public static func daysInMonths(year: Int) -> [Int] {
            isLeapYear(year) ? daysInLeapYearMonths : daysInCommonYearMonths
        }

        internal static func daysInMonth(year: Int, month: Int) -> Int {
            let months = daysInMonths(year: year)

            return months[month - 1]
        }
    }

    extension Calendar.Gregorian {
        public typealias DateTime = Calendar::DateTime<Calendar.Gregorian.Date>
        public typealias Epoch = Time.Epoch<DateTime>

        public static func calendar() -> sending Calendar::Calendar.System<Date> {
            Calendar::Calendar.System(dayNumber: dayNumber, date: date)
        }
    }

    extension Calendar.Gregorian {

        public static func dayNumber(of date: Date) throws(Calendar::Calendar.System<Calendar.Gregorian.Date>.Encode.Error) -> DayNumber {
            let day = fixedDay(year: date.year, month: date.month, day: date.day)
            guard let rawValue = Int64(exactly: day) else { throw .unsupported }
            return DayNumber(rawValue: rawValue)
        }

        public static func date(on day: DayNumber) throws(Calendar::Calendar.System<Calendar.Gregorian.Date>.Decode.Error) -> Date {

            let shifted = Int128(day.rawValue) + 305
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
            let year = Int128(year.rawValue) - (month.rawValue <= 2 ? 1 : 0)
            let era = floorDivide(year, by: 400)
            let yearOfEra = year - era * 400
            let month = Int128(month.rawValue) + (month.rawValue > 2 ? -3 : 9)
            let dayOfYear = (153 * month + 2) / 5 + Int128(day.rawValue) - 1
            let dayOfEra = yearOfEra * 365 + yearOfEra / 4 - yearOfEra / 100 + dayOfYear
            return era * 146_097 + dayOfEra - 305
        }

        private static func floorDivide(_ value: Int128, by divisor: Int128) -> Int128 {
            let quotient = value / divisor
            return value % divisor < 0 ? quotient - 1 : quotient
        }
    }
#endif
