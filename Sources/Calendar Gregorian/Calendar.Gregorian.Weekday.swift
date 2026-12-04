#if Gregorian
    public import Calendar
    extension Calendar.Gregorian.Weekday {

        public init(
            year: Calendar.Gregorian.Year,
            month: Calendar.Gregorian.Month,
            day: Calendar.Gregorian.Month.Day
        ) {
            self = Self.calculate(year: year, month: month, day: day)
        }

        public static func calculate(
            year: Calendar.Gregorian.Year,
            month: Calendar.Gregorian.Month,
            day: Calendar.Gregorian.Month.Day
        ) -> Calendar.Gregorian.Weekday {
            let days = Calendar.Gregorian.fixedDay(year: year, month: month, day: day)
            let remainder = days % 7
            let gregorianDay = remainder < 0 ? remainder + 7 : remainder

            switch gregorianDay {
            case 0: return .sunday
            case 1: return .monday
            case 2: return .tuesday
            case 3: return .wednesday
            case 4: return .thursday
            case 5: return .friday
            default: return .saturday
            }
        }

        public init(year: Int, month: Int, day: Int) throws(Calendar.Gregorian.Week.Day.Error) {
            let y = Calendar.Gregorian.Year(year)

            let m: Calendar.Gregorian.Month
            do throws(Calendar.Gregorian.Month.Error) {
                m = try Calendar.Gregorian.Month(month)
            } catch {
                throw Error.invalidMonth(month)
            }

            let d: Calendar.Gregorian.Month.Day
            do throws(Calendar.Gregorian.Month.Day.Error) {
                d = try Calendar.Gregorian.Month.Day(day, in: m, year: y)
            } catch {
                throw Error.invalidDay(day, month: month, year: year)
            }

            self.init(year: y, month: m, day: d)
        }
    }
#endif
