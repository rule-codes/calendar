#if Gregorian
@_spi(Internal) public import Calendar
@_spi(Internal) public import Time

extension Calendar::DateTime where Date == Calendar.Gregorian.Date {

    @_spi(Internal)
    public init(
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

extension Calendar::DateTime where Date == Calendar.Gregorian.Date {

    public init(
        year: Int,
        month: Int,
        day: Int,
        hour: Int,
        minute: Int,
        second: Int,
        millisecond: Int = 0,
        microsecond: Int = 0,
        nanosecond: Int = 0
    ) throws(Calendar.Gregorian.DateTime.Error) {
        let m: Calendar.Gregorian.Month
        do throws(Calendar.Gregorian.Month.Error) {
            m = try Calendar.Gregorian.Month(month)
        } catch {
            throw Error.monthOutOfRange(month)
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

    public init(
        year: Int,
        month: Calendar.Gregorian.Month,
        day: Int,
        hour: Int = 0,
        minute: Int = 0,
        second: Int = 0,
        millisecond: Int = 0,
        microsecond: Int = 0,
        nanosecond: Int = 0
    ) throws(Calendar.Gregorian.DateTime.Error) {
        let y = Calendar.Gregorian.Year(year)
        let m = month

        let date: Calendar.Gregorian.Date
        do throws(Calendar.Gregorian.Month.Day.Error) {
            date = try Calendar.Gregorian.Date(year: y, month: m, day: day)
        } catch {
            throw Error.dayOutOfRange(day, month: month.rawValue, year: year)
        }

        let h: Time.Day.Hour
        guard let hourCount = UInt(exactly: hour) else { throw Error.hourOutOfRange(hour) }
        do throws(Time.Day.Hour.Error) {
            h = try Time.Day.Hour(Cardinal(hourCount))
        } catch {
            throw Error.hourOutOfRange(hour)
        }

        let min: Time.Hour.Minute
        guard let minuteCount = UInt(exactly: minute) else { throw Error.minuteOutOfRange(minute) }
        do throws(Time.Hour.Minute.Error) {
            min = try Time.Hour.Minute(Cardinal(minuteCount))
        } catch {
            throw Error.minuteOutOfRange(minute)
        }

        let s: Time.Minute.Second
        guard let secondCount = UInt(exactly: second) else { throw Error.secondOutOfRange(second) }
        do throws(Time.Minute.Second.Error) {
            s = try Time.Minute.Second(Cardinal(secondCount))
        } catch {
            throw Error.secondOutOfRange(second)
        }

        let ms: Time.Second.Millisecond
        guard let millisecondCount = UInt(exactly: millisecond) else { throw Error.millisecondOutOfRange(millisecond) }
        do throws(Time.Second.Millisecond.Error) {
            ms = try Time.Second.Millisecond(Cardinal(millisecondCount))
        } catch {
            throw Error.millisecondOutOfRange(millisecond)
        }

        let us: Time.Millisecond.Microsecond
        guard let microsecondCount = UInt(exactly: microsecond) else { throw Error.microsecondOutOfRange(microsecond) }
        do throws(Time.Millisecond.Microsecond.Error) {
            us = try Time.Millisecond.Microsecond(Cardinal(microsecondCount))
        } catch {
            throw Error.microsecondOutOfRange(microsecond)
        }

        let ns: Time.Microsecond.Nanosecond
        guard let nanosecondCount = UInt(exactly: nanosecond) else { throw Error.nanosecondOutOfRange(nanosecond) }
        do throws(Time.Microsecond.Nanosecond.Error) {
            ns = try Time.Microsecond.Nanosecond(Cardinal(nanosecondCount))
        } catch {
            throw Error.nanosecondOutOfRange(nanosecond)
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

extension Calendar::DateTime where Date == Calendar.Gregorian.Date {

    public init(
        secondsSinceEpoch: Int
    ) {
        let (year, month, day, hour, minute, second) = Calendar.Gregorian.Conversion
            .componentsRaw(fromSecondsSinceEpoch: secondsSinceEpoch)

        self = .init(
            _unchecked: (),
            year: year,
            month: month,
            day: day,
            hour: hour,
            minute: minute,
            second: second,
            millisecond: 0,
            microsecond: 0,
            nanosecond: 0
        )
    }

    public init(
        secondsSinceEpoch: Int,
        nanoseconds: Int
    ) throws(Calendar.Gregorian.DateTime.Error) {
        guard nanoseconds >= 0 && nanoseconds < 1_000_000_000 else {
            throw Error.nanosecondOutOfRange(nanoseconds)
        }

        let (year, month, day, hour, minute, second) = Calendar.Gregorian.Conversion
            .componentsRaw(fromSecondsSinceEpoch: secondsSinceEpoch)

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

    @_spi(Internal)
    public init(
        _unchecked: (),
        secondsSinceEpoch: Int,
        nanoseconds: Int
    ) {
        let (year, month, day, hour, minute, second) = Calendar.Gregorian.Conversion
            .componentsRaw(fromSecondsSinceEpoch: secondsSinceEpoch)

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

extension Calendar::DateTime where Date == Calendar.Gregorian.Date {

    public static func totalNanoseconds(
        millisecond: Time.Second.Millisecond,
        microsecond: Time.Millisecond.Microsecond,
        nanosecond: Time.Microsecond.Nanosecond
    ) -> Int {
        Int(bitPattern: Time.nanoseconds(millisecond: millisecond, microsecond: microsecond, nanosecond: nanosecond))
    }

    public var weekday: Calendar.Gregorian.Weekday {
        Self.weekday(year: year, month: month, day: day)
    }

    public static func weekday(
        year: Calendar.Gregorian.Year,
        month: Calendar.Gregorian.Month,
        day: Calendar.Gregorian.Month.Day
    ) -> Calendar.Gregorian.Weekday {
        Calendar.Gregorian.Weekday(year: year, month: month, day: day)
    }

    public var secondsSinceEpoch: Int128 {
        Self.secondsSinceEpoch(from: self)
    }

    public static func secondsSinceEpoch(from time: Self) -> Int128 {
        Calendar.Gregorian.Conversion.secondsSinceEpoch(from: time)
    }
}

@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Calendar::DateTime where Date == Calendar.Gregorian.Date {

    public init(_ instant: Time.Instant) {

        self = .init(
            _unchecked: (),
            secondsSinceEpoch: Int(instant.seconds),
            nanoseconds: Int(instant.nanoseconds)
        )
    }
}

extension Calendar::DateTime where Date == Calendar.Gregorian.Date {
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

extension Calendar::DateTime where Date == Calendar.Gregorian.Date {
    public init(
        date: Calendar.Gregorian.Date,
        hour: Int,
        minute: Int = 0,
        second: Int = 0,
        millisecond: Int = 0,
        microsecond: Int = 0,
        nanosecond: Int = 0
    ) throws(Calendar.Gregorian.DateTime.Error) {
        try self.init(
            year: date.year.rawValue,
            month: date.month,
            day: date.day.rawValue,
            hour: hour,
            minute: minute,
            second: second,
            millisecond: millisecond,
            microsecond: microsecond,
            nanosecond: nanosecond
        )
    }
}
#endif
