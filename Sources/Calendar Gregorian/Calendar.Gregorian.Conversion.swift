#if Gregorian
    public import Calendar
    internal import Cardinal
    internal import Difference
    internal import Magnitude
    internal import Polarity
    public import Time

    extension Calendar.Gregorian {

        public enum Conversion {}
    }

    extension Calendar.Gregorian.Conversion {
        static let unixEpochDay: Int128 = 719_163

        /// The seconds from 1970-01-01 00:00:00 to `components`, without its fraction of a second.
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

        @available(*, deprecated, renamed: "seconds(from:)")
        public static func secondsSinceEpoch(from components: Calendar.Gregorian.Moment) -> Int128 {
            seconds(from: components)
        }

        static func seconds(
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

        static func components(
            fromSecondsSinceEpoch secondsSinceEpoch: Int
        ) -> (year: Int, month: Int, day: Int, hour: Int, minute: Int, second: Int) {
            let clock = Time.Conversion.components(fromSeconds: secondsSinceEpoch)

            let day = Calendar.Day(rawValue: Int64(clock.days) + Int64(unixEpochDay))
            do throws(Calendar::Calendar.System<Calendar.Gregorian.Date>.Decode.Error) {
                let date = try Calendar.Gregorian.date(on: day)
                return (
                    Int(date.year), Int(date.month), Int(date.day),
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

    extension Calendar.Gregorian.Conversion {

        public static func instant(
            from local: Calendar.Gregorian.Moment,
            in zone: Time.Zone = .utc
        ) throws(Error) -> Time.Instant {
            guard let seconds = Int64(exactly: seconds(from: local)) else { throw .overflow }
            let coordinate = Time.Instant(
                _unchecked: (),
                secondsSinceUnixEpoch: seconds,
                nanosecondFraction: Int32(local.totalNanoseconds)
            )
            let offset = duration(of: zone)
            do {
                return try coordinate.advanced(exactly: Swift::Duration(attoseconds: -offset.attoseconds))
            } catch {
                throw .overflow
            }
        }

        public static func moment(
            from instant: Time.Instant,
            in zone: Time.Zone = .utc
        ) throws(Error) -> Calendar.Gregorian.Moment {
            let offset = duration(of: zone)
            let local: Time.Instant
            do {
                local = try instant.advanced(exactly: offset)
            } catch {
                throw .overflow
            }

            guard let seconds = Int(exactly: local.secondsSinceUnixEpoch) else { throw .overflow }
            return Calendar.Gregorian.Moment(
                _unchecked: (),
                secondsSinceEpoch: seconds,
                nanoseconds: Int(instant.nanosecondFraction)
            )
        }

        @available(*, deprecated, renamed: "moment(from:in:)")
        public static func dateTime(
            from instant: Time.Instant,
            in zone: Time.Zone = .utc
        ) throws(Error) -> Calendar.Gregorian.Moment {
            try moment(from: instant, in: zone)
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

        private static func duration(of zone: Time.Zone) -> Swift::Duration {
            let offset = zone.offset.underlying
            let magnitude = Int128(UInt(bitPattern: Int(bitPattern: offset.magnitude.value)))
            let seconds = offset.polarity == .negative ? -magnitude : magnitude
            return Swift::Duration(attoseconds: seconds * 1_000_000_000_000_000_000)
        }
    }
#endif
