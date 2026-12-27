#if Gregorian
    public import Calendar

    extension Calendar.Gregorian.Week {
        public enum Day {
            case sunday
            case monday
            case tuesday
            case wednesday
            case thursday
            case friday
            case saturday
        }
    }

    extension Calendar.Gregorian.Week.Day: Sendable {}
    extension Calendar.Gregorian.Week.Day: Equatable {}
    extension Calendar.Gregorian.Week.Day: Hashable {}
    extension Calendar.Gregorian.Week.Day: CaseIterable {}

    extension Calendar.Gregorian.Week.Day {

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
        ) -> Calendar.Gregorian.Week.Day {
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

        public init<Value: BinaryInteger>(
            year: Value,
            month: Value,
            day: Value
        ) throws(Calendar.Gregorian.Week.Day.Error) {
            guard let number = Int(exactly: year) else { throw Error.invalidYear(Int(clamping: year)) }
            let y = Calendar.Gregorian.Year(rawValue: number)
            let m: Calendar.Gregorian.Month
            do throws(Calendar.Gregorian.Month.Error) {
                m = try Calendar.Gregorian.Month(month)
            } catch {
                throw Error.invalidMonth(Int(clamping: month))
            }
            let d: Calendar.Gregorian.Month.Day
            do throws(Calendar.Gregorian.Month.Day.Error) {
                d = try Calendar.Gregorian.Month.Day(day, in: m, year: y)
            } catch {
                throw Error.invalidDay(Int(clamping: day), month: Int(m), year: Int(y))
            }
            self.init(year: y, month: m, day: d)
        }
    }
#endif
