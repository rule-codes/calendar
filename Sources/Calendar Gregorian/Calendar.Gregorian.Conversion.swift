#if Gregorian
    public import Calendar
    internal import Time

    extension Calendar.Gregorian {

        public enum Conversion {}
    }

    extension Calendar.Gregorian.Conversion {
        static let unixEpochDay: Int128 = 719_163

        public static func secondsSinceEpoch(from components: Calendar.Gregorian.DateTime) -> Int128 {
            secondsSinceEpoch(
                year: components.year,
                month: components.month,
                day: components.day,
                hour: components.hour,
                minute: components.minute,
                second: components.second
            )
        }

        static func secondsSinceEpoch(
            year: Calendar.Gregorian.Year,
            month: Calendar.Gregorian.Month,
            day: Calendar.Gregorian.Month.Day,
            hour: Time.Day.Hour,
            minute: Time.Hour.Minute,
            second: Time.Minute.Second
        ) -> Int128 {
            let days = Calendar.Gregorian.fixedDay(year: year, month: month, day: day) - unixEpochDay
            return days * Int128(Time.Conversion.secondsPerDay)
                + Int128(Time.Conversion.seconds(hour: hour, minute: minute, second: second))
        }

        static func componentsRaw(
            fromSecondsSinceEpoch secondsSinceEpoch: Int
        ) -> (year: Int, month: Int, day: Int, hour: Int, minute: Int, second: Int) {
            let clock = Time.Conversion.components(fromSeconds: secondsSinceEpoch)

            let day = DayNumber(rawValue: Int64(clock.days) + Int64(unixEpochDay))
            do throws(Calendar::Calendar.System<Calendar.Gregorian.Date>.Decode.Error) {
                let date = try Calendar.Gregorian.date(on: day)
                return (
                    date.year.rawValue, date.month.rawValue, date.day.rawValue,
                    clock.hour.value, clock.minute.value, clock.second.value
                )
            } catch {
                preconditionFailure("Unix coordinate has no representable Calendar.Gregorian date")
            }
        }

        static func daysSinceEpoch(
            year: Calendar.Gregorian.Year,
            month: Calendar.Gregorian.Month,
            day: Calendar.Gregorian.Month.Day
        ) -> Int128 {
            Calendar.Gregorian.fixedDay(year: year, month: month, day: day) - unixEpochDay
        }
    }
#endif
