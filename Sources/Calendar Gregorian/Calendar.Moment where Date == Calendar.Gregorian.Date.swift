#if Gregorian
    public import Calendar
    @_spi(Internal) public import Time

    extension Calendar.Moment where Date == Calendar.Gregorian.Date {

        package init(
            _unchecked: Void,
            year: Int,
            month: Int,
            day: Int,
            hour: Int,
            minute: Int,
            second: Int,
            millisecond: Int = 0,
            microsecond: Int = 0,
            nanosecond: Int = 0
        ) {
            self = Self(
                date: .init(
                    unchecked: Calendar.Gregorian.Year(year),
                    month: Calendar.Gregorian.Month(unchecked: month),
                    day: Calendar.Gregorian.Month.Day(unchecked: day)
                ),
                hour: Time.Day.Hour(unchecked: Cardinal(UInt(hour))),
                minute: Time.Hour.Minute(unchecked: Cardinal(UInt(minute))),
                second: Time.Minute.Second(unchecked: Cardinal(UInt(second))),
                millisecond: Time.Second.Millisecond(unchecked: Cardinal(UInt(millisecond))),
                microsecond: Time.Millisecond.Microsecond(unchecked: Cardinal(UInt(microsecond))),
                nanosecond: Time.Microsecond.Nanosecond(unchecked: Cardinal(UInt(nanosecond)))
            )
        }
    }

    extension Calendar.Moment where Date == Calendar.Gregorian.Date {

        public init<Value: BinaryInteger>(
            year: Value,
            month: Value,
            day: Value,
            hour: Value,
            minute: Value,
            second: Value,
            millisecond: Value = 0,
            microsecond: Value = 0,
            nanosecond: Value = 0
        ) throws(Calendar.Gregorian.Moment.Error) {
            let m: Calendar.Gregorian.Month
            do throws(Calendar.Gregorian.Month.Error) {
                m = try Calendar.Gregorian.Month(month)
            } catch {
                throw Error.monthOutOfRange(Int(clamping: month))
            }
            try self.init(
                year: year,
                month: m,
                day: day,
                hour: hour,
                minute: minute,
                second: second,
                millisecond: millisecond,
                microsecond: microsecond,
                nanosecond: nanosecond
            )
        }

        public init<Value: BinaryInteger>(
            year: Value,
            month: Calendar.Gregorian.Month,
            day: Value,
            hour: Value = 0,
            minute: Value = 0,
            second: Value = 0,
            millisecond: Value = 0,
            microsecond: Value = 0,
            nanosecond: Value = 0
        ) throws(Calendar.Gregorian.Moment.Error) {
            let y = Calendar.Gregorian.Year(year)

            let date: Calendar.Gregorian.Date
            do throws(Calendar.Gregorian.Month.Day.Error) {
                date = try Calendar.Gregorian.Date(year: y, month: month, day: day)
            } catch {
                throw Error.dayOutOfRange(Int(clamping: day), month: Int(month), year: Int(y))
            }

            let h: Time.Day.Hour
            guard let hourCount = UInt(exactly: hour) else { throw Error.hourOutOfRange(Int(clamping: hour)) }
            do throws(Time.Day.Hour.Error) {
                h = try Time.Day.Hour(Cardinal(hourCount))
            } catch {
                throw Error.hourOutOfRange(Int(clamping: hour))
            }

            let min: Time.Hour.Minute
            guard let minuteCount = UInt(exactly: minute) else { throw Error.minuteOutOfRange(Int(clamping: minute)) }
            do throws(Time.Hour.Minute.Error) {
                min = try Time.Hour.Minute(Cardinal(minuteCount))
            } catch {
                throw Error.minuteOutOfRange(Int(clamping: minute))
            }

            let s: Time.Minute.Second
            guard let secondCount = UInt(exactly: second) else { throw Error.secondOutOfRange(Int(clamping: second)) }
            do throws(Time.Minute.Second.Error) {
                s = try Time.Minute.Second(Cardinal(secondCount))
            } catch {
                throw Error.secondOutOfRange(Int(clamping: second))
            }

            let ms: Time.Second.Millisecond
            guard let millisecondCount = UInt(exactly: millisecond) else { throw Error.millisecondOutOfRange(Int(clamping: millisecond)) }
            do throws(Time.Second.Millisecond.Error) {
                ms = try Time.Second.Millisecond(Cardinal(millisecondCount))
            } catch {
                throw Error.millisecondOutOfRange(Int(clamping: millisecond))
            }

            let us: Time.Millisecond.Microsecond
            guard let microsecondCount = UInt(exactly: microsecond) else { throw Error.microsecondOutOfRange(Int(clamping: microsecond)) }
            do throws(Time.Millisecond.Microsecond.Error) {
                us = try Time.Millisecond.Microsecond(Cardinal(microsecondCount))
            } catch {
                throw Error.microsecondOutOfRange(Int(clamping: microsecond))
            }

            let ns: Time.Microsecond.Nanosecond
            guard let nanosecondCount = UInt(exactly: nanosecond) else { throw Error.nanosecondOutOfRange(Int(clamping: nanosecond)) }
            do throws(Time.Microsecond.Nanosecond.Error) {
                ns = try Time.Microsecond.Nanosecond(Cardinal(nanosecondCount))
            } catch {
                throw Error.nanosecondOutOfRange(Int(clamping: nanosecond))
            }

            self.init(
                date: date,
                hour: h,
                minute: min,
                second: s,
                millisecond: ms,
                microsecond: us,
                nanosecond: ns
            )
        }
    }

    extension Calendar.Moment where Date == Calendar.Gregorian.Date {

        /// The moment `secondsSinceEpoch` seconds after 1970-01-01 00:00:00; a value outside `Int` stops the
        /// program.
        public init(
            secondsSinceEpoch: some BinaryInteger
        ) {
            self.init(_unchecked: (), secondsSinceEpoch: Int(secondsSinceEpoch), nanoseconds: 0)
        }

        /// The moment `secondsSinceEpoch` seconds and `nanoseconds` after 1970-01-01 00:00:00; a number of
        /// seconds outside `Int` stops the program.
        public init(
            secondsSinceEpoch: some BinaryInteger,
            nanoseconds: some BinaryInteger
        ) throws(Calendar.Gregorian.Moment.Error) {
            guard let nanoseconds = Int(exactly: nanoseconds), nanoseconds >= 0 && nanoseconds < 1_000_000_000 else {
                throw Error.nanosecondOutOfRange(Int(clamping: nanoseconds))
            }
            self.init(_unchecked: (), secondsSinceEpoch: Int(secondsSinceEpoch), nanoseconds: nanoseconds)
        }

        package init(
            _unchecked: (),
            secondsSinceEpoch: Int,
            nanoseconds: Int
        ) {
            let (year, month, day, hour, minute, second) = Calendar.Gregorian.Conversion
                .components(fromSecondsSinceEpoch: secondsSinceEpoch)

            let millisecond = nanoseconds / 1_000_000
            let microsecond = (nanoseconds % 1_000_000) / 1_000
            let nanosecond = nanoseconds % 1_000

            self = .init(
                _unchecked: (),
                year: year,
                month: month,
                day: day,
                hour: hour,
                minute: minute,
                second: second,
                millisecond: millisecond,
                microsecond: microsecond,
                nanosecond: nanosecond
            )
        }
    }

    extension Calendar.Moment where Date == Calendar.Gregorian.Date {

        @available(*, deprecated, renamed: "Time.nanoseconds(millisecond:microsecond:nanosecond:)")
        public static func totalNanoseconds(
            millisecond: Time.Second.Millisecond,
            microsecond: Time.Millisecond.Microsecond,
            nanosecond: Time.Microsecond.Nanosecond
        ) -> Int {
            Int(bitPattern: Time.nanoseconds(millisecond: millisecond, microsecond: microsecond, nanosecond: nanosecond))
        }

        public var weekday: Calendar.Gregorian.Week.Day {
            Self.weekday(year: year, month: month, day: day)
        }

        public static func weekday(
            year: Calendar.Gregorian.Year,
            month: Calendar.Gregorian.Month,
            day: Calendar.Gregorian.Month.Day
        ) -> Calendar.Gregorian.Week.Day {
            Calendar.Gregorian.Week.Day(year: year, month: month, day: day)
        }

        /// The seconds from 1970-01-01 00:00:00 to this moment, without its fraction of a second.
        public var seconds: Int128 {
            Self.seconds(from: self)
        }

        @available(*, deprecated, renamed: "seconds")
        public var secondsSinceEpoch: Int128 { seconds }

        /// The seconds from 1970-01-01 00:00:00 to `time`, without its fraction of a second.
        public static func seconds(from time: Self) -> Int128 {
            Calendar.Gregorian.Conversion.seconds(from: time)
        }

        @available(*, deprecated, renamed: "seconds(from:)")
        public static func secondsSinceEpoch(from time: Self) -> Int128 {
            seconds(from: time)
        }
    }

    @available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
    extension Calendar.Moment where Date == Calendar.Gregorian.Date {

        public init(_ instant: Time.Instant) {

            self = .init(
                _unchecked: (),
                secondsSinceEpoch: Int(instant.seconds),
                nanoseconds: Int(instant.nanoseconds)
            )
        }
    }

    extension Calendar.Moment where Date == Calendar.Gregorian.Date {
        public var year: Calendar.Gregorian.Year { date.year }
        public var month: Calendar.Gregorian.Month { date.month }
        public var day: Calendar.Gregorian.Month.Day { date.day }

        public init(
            year: Calendar.Gregorian.Year,
            month: Calendar.Gregorian.Month,
            day: Calendar.Gregorian.Month.Day,
            hour: Time.Day.Hour = .zero,
            minute: Time.Hour.Minute = .zero,
            second: Time.Minute.Second = .zero,
            millisecond: Time.Second.Millisecond = .zero,
            microsecond: Time.Millisecond.Microsecond = .zero,
            nanosecond: Time.Microsecond.Nanosecond = .zero
        ) throws(Calendar.Gregorian.Month.Day.Error) {
            self.init(
                date: try Calendar.Gregorian.Date(year: year, month: month, day: day),
                hour: hour,
                minute: minute,
                second: second,
                millisecond: millisecond,
                microsecond: microsecond,
                nanosecond: nanosecond
            )
        }
    }

    extension Calendar.Moment where Date == Calendar.Gregorian.Date {
        public init<Value: BinaryInteger>(
            date: Calendar.Gregorian.Date,
            hour: Value,
            minute: Value = 0,
            second: Value = 0,
            millisecond: Value = 0,
            microsecond: Value = 0,
            nanosecond: Value = 0
        ) throws(Calendar.Gregorian.Moment.Error) {
            try self.init(
                year: Int(date.year),
                month: date.month,
                day: Int(date.day),
                hour: Int(clamping: hour),
                minute: Int(clamping: minute),
                second: Int(clamping: second),
                millisecond: Int(clamping: millisecond),
                microsecond: Int(clamping: microsecond),
                nanosecond: Int(clamping: nanosecond)
            )
        }
    }

    extension Calendar.Moment where Date == Calendar.Gregorian.Date {
        public func instant(in zone: Time.Zone = .utc) throws(Calendar.Gregorian.Conversion.Error) -> Time.Instant {
            try Calendar.Gregorian.Conversion.instant(from: self, in: zone)
        }

        public func instant(in rule: Time.Zone.Rule) throws(Calendar.Gregorian.Conversion.Error) -> Time.Instant {
            try Calendar.Gregorian.Conversion.instant(from: self, in: rule)
        }

        public init(
            instant: Time.Instant,
            in rule: Time.Zone.Rule
        ) throws(Calendar.Gregorian.Conversion.Error) {
            self = try Calendar.Gregorian.Conversion.moment(from: instant, in: rule.offset(at: instant))
        }

        public init(
            instant: Time.Instant,
            in zone: Time.Zone = .utc
        ) throws(Calendar.Gregorian.Conversion.Error) {
            self = try Calendar.Gregorian.Conversion.moment(from: instant, in: zone)
        }
    }
#endif
