#if Gregorian
    public import Calendar
    internal import Cardinal
    public import Time

    extension Calendar.Gregorian {

        public enum Conversion {}
    }

    extension Calendar.Gregorian.Conversion {
        static let unixEpochDay: Int64 = 719_163

        public static func seconds(from components: Calendar.Gregorian.Moment) -> Int128 {
            seconds(
                year: components.year,
                month: components.month,
                day: components.day,
                hour: components.hour,
                minute: components.minute,
                second: components.second
            )
        }

        static func seconds(
            year: Calendar.Gregorian.Year,
            month: Calendar.Gregorian.Month,
            day: Calendar.Gregorian.Month.Day,
            hour: Time.Day.Hour,
            minute: Time.Hour.Minute,
            second: Time.Minute.Second
        ) -> Int128 {
            midnight(year: year, month: month, day: day)
                &+ Int128(Int(bitPattern: Time.Conversion.seconds(hour: hour, minute: minute, second: second)))
        }

        static func midnight(
            year: Calendar.Gregorian.Year,
            month: Calendar.Gregorian.Month,
            day: Calendar.Gregorian.Month.Day
        ) -> Int128 {
            daysSinceEpoch(year: year, month: month, day: day) &* Int128(Time.Conversion.Seconds.day)
        }

        static func components(
            fromSecondsSinceEpoch secondsSinceEpoch: Int64
        ) -> (date: Calendar.Gregorian.Date, hour: Time.Day.Hour, minute: Time.Hour.Minute, second: Time.Minute.Second) {
            let clock = Time.Conversion.components(fromSeconds: secondsSinceEpoch)
            let (year, month, day) = Calendar.Gregorian.components(on: Calendar.Day(rawValue: clock.days &+ unixEpochDay))
            let date = Calendar.Gregorian.Date(
                unchecked: Calendar.Gregorian.Year(rawValue: Int(truncatingIfNeeded: year)),
                month: month,
                day: day
            )
            return (date, clock.hour, clock.minute, clock.second)
        }

        static func daysSinceEpoch(
            year: Calendar.Gregorian.Year,
            month: Calendar.Gregorian.Month,
            day: Calendar.Gregorian.Month.Day
        ) -> Int128 {
            Calendar.Gregorian.fixedDay(year: year, month: month, day: day) &- Int128(unixEpochDay)
        }
    }

    extension Calendar.Gregorian.Conversion {

        public static func instant(
            from local: Calendar.Gregorian.Moment,
            in zone: Time.Zone = .utc
        ) throws(Error) -> Time.Instant {
            guard let seconds = Int64(exactly: seconds(from: local)) else { throw .overflow }
            do throws(Time.Instant.Error) {
                let coordinate = try Time.Instant(
                    secondsSinceUnixEpoch: seconds,
                    nanosecondFraction: Int32(truncatingIfNeeded: local.totalNanoseconds)
                )
                return try coordinate.advanced(exactly: zone.inverted().duration)
            } catch {
                throw .overflow
            }
        }

        public static func moment(
            from instant: Time.Instant,
            in zone: Time.Zone = .utc
        ) throws(Error) -> Calendar.Gregorian.Moment {
            let local: Time.Instant
            do {
                local = try instant.advanced(exactly: zone.duration)
            } catch {
                throw .overflow
            }

            return Calendar.Gregorian.Moment(
                _unchecked: (),
                secondsSinceEpoch: local.seconds,
                nanoseconds: Int(instant.nanoseconds)
            )
        }

        public static func instant(
            from local: Calendar.Gregorian.Moment,
            in rule: Time.Zone.Rule
        ) throws(Error) -> Time.Instant {
            let coordinate = try instant(from: local)
            do throws(Time.Instant.Error) {
                return try rule.instant(local: coordinate, ambiguous: .earlier, skipped: .later)
            } catch {
                throw .overflow
            }
        }
    }
#endif
