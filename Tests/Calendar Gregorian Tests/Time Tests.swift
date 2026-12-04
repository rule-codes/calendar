#if Gregorian
    import Testing

    @_spi(Internal) @testable import Calendar
    @_spi(Internal) @testable import Calendar_Gregorian
    @_spi(Internal) @testable import Time

    enum `Time Tests` {}

    extension `Time Tests` {
        @Suite
        struct `Time Target Tests` {

            @Test
            func `GregorianCalendar - Leap Year`() {

                #expect(Calendar.Gregorian.isLeapYear(Calendar.Gregorian.Year(2000)) == true)

                #expect(Calendar.Gregorian.isLeapYear(Calendar.Gregorian.Year(2100)) == false)

                #expect(Calendar.Gregorian.isLeapYear(Calendar.Gregorian.Year(2024)) == true)

                #expect(Calendar.Gregorian.isLeapYear(Calendar.Gregorian.Year(2023)) == false)
            }

            @Test
            func `GregorianCalendar - Days in Month`() {
                #expect(
                    Calendar.Gregorian
                        .days(in: Calendar.Gregorian.Year(2024))[Int(Calendar.Gregorian.Month(unchecked: 2)) - 1] == 29
                )
                #expect(
                    Calendar.Gregorian
                        .days(in: Calendar.Gregorian.Year(2023))[Int(Calendar.Gregorian.Month(unchecked: 2)) - 1] == 28
                )
                #expect(
                    Calendar.Gregorian.days(in: Calendar.Gregorian.Year(2024))[Int(Calendar.Gregorian.Month(unchecked: 1)) - 1] == 31
                )
                #expect(
                    Calendar.Gregorian.days(in: Calendar.Gregorian.Year(2024))[Int(Calendar.Gregorian.Month(unchecked: 4)) - 1] == 30
                )
            }

            @Test
            func `Weekday - Calculate from Date`() throws {

                let monday = try Calendar.Gregorian.Week.Day(year: 2024, month: 1, day: 1)
                #expect(monday == .monday)

                let sunday = try Calendar.Gregorian.Week.Day(year: 2024, month: 1, day: 7)
                #expect(sunday == .sunday)

                let monday2 = try Calendar.Gregorian.Week.Day(year: 2024, month: 1, day: 15)
                #expect(monday2 == .monday)
            }

            @Test
            func `Weekday - All Cases`() {
                let allCases = Calendar.Gregorian.Week.Day.allCases
                #expect(allCases.count == 7)
                #expect(allCases.contains(.monday))
                #expect(allCases.contains(.sunday))
            }

            @Test
            func `Weekday - Known Dates`() throws {

                let independence = try Calendar.Gregorian.Week.Day(year: 1776, month: 7, day: 4)
                #expect(independence == .thursday)

                let millennium = try Calendar.Gregorian.Week.Day(year: 1999, month: 12, day: 31)
                #expect(millennium == .friday)

                let y2k = try Calendar.Gregorian.Week.Day(year: 2000, month: 1, day: 1)
                #expect(y2k == .saturday)
            }

            @Test
            func `Weekday - Invalid Date Throws`() {

                #expect(throws: Calendar.Gregorian.Week.Day.Error.self) {
                    try Calendar.Gregorian.Week.Day(year: 2024, month: 13, day: 1)
                }

                #expect(throws: Calendar.Gregorian.Week.Day.Error.self) {
                    try Calendar.Gregorian.Week.Day(year: 2024, month: 2, day: 30)
                }

                #expect(throws: Calendar.Gregorian.Week.Day.Error.self) {
                    try Calendar.Gregorian.Week.Day(year: 2023, month: 2, day: 29)
                }
            }

            @Test
            func `DateComponents - Validation`() throws {

                let valid = try Calendar::Calendar.Gregorian.Moment(
                    year: 2024,
                    month: 1,
                    day: 15,
                    hour: 12,
                    minute: 30,
                    second: 45,
                    millisecond: 123,
                    microsecond: 456,
                    nanosecond: 789
                )
                #expect(valid.year.rawValue == 2024)
                #expect(valid.month == 1)
                #expect(valid.day == 15)
                #expect(valid.hour.value == 12)
                #expect(valid.minute.value == 30)
                #expect(valid.second.value == 45)
                #expect(valid.millisecond.value == 123)
                #expect(valid.microsecond.value == 456)
                #expect(valid.nanosecond.value == 789)

                #expect(valid.totalNanoseconds == 123_456_789)

                #expect(throws: Calendar::Calendar.Gregorian.Moment.Error.self) {
                    try Calendar::Calendar.Gregorian.Moment(year: 2024, month: 13, day: 1, hour: 0, minute: 0, second: 0)
                }

                #expect(throws: Calendar::Calendar.Gregorian.Moment.Error.self) {
                    try Calendar::Calendar.Gregorian.Moment(year: 2024, month: 2, day: 30, hour: 0, minute: 0, second: 0)
                }

                #expect(throws: Calendar::Calendar.Gregorian.Moment.Error.self) {
                    try Calendar::Calendar.Gregorian.Moment(year: 2024, month: 1, day: 1, hour: 24, minute: 0, second: 0)
                }

                #expect(throws: Calendar::Calendar.Gregorian.Moment.Error.self) {
                    try Calendar::Calendar.Gregorian.Moment(year: 2024, month: 1, day: 1, hour: 0, minute: 60, second: 0)
                }

                #expect(throws: Calendar::Calendar.Gregorian.Moment.Error.self) {
                    try Calendar::Calendar.Gregorian.Moment(year: 2024, month: 1, day: 1, hour: 0, minute: 0, second: 61)
                }

                #expect(throws: Calendar::Calendar.Gregorian.Moment.Error.self) {
                    try Calendar::Calendar.Gregorian.Moment(year: 2024, month: 1, day: 1, hour: 0, minute: 0, second: 0, millisecond: 1000)
                }

                #expect(throws: Calendar::Calendar.Gregorian.Moment.Error.self) {
                    try Calendar::Calendar.Gregorian.Moment(year: 2024, month: 1, day: 1, hour: 0, minute: 0, second: 0, microsecond: 1000)
                }

                #expect(throws: Calendar::Calendar.Gregorian.Moment.Error.self) {
                    try Calendar::Calendar.Gregorian.Moment(year: 2024, month: 1, day: 1, hour: 0, minute: 0, second: 0, nanosecond: 1000)
                }

                #expect(throws: Calendar::Calendar.Gregorian.Moment.Error.secondOutOfRange(60)) {
                    try Calendar::Calendar.Gregorian.Moment(year: 2024, month: 1, day: 1, hour: 23, minute: 59, second: 60)
                }
            }

            @Test
            func `EpochConversion - Round Trip`() throws {

                let epoch = Calendar::Calendar.Gregorian.Moment(secondsSinceEpoch: 0)
                #expect(epoch.year.rawValue == 1970)
                #expect(epoch.month == 1)
                #expect(epoch.day == 1)
                #expect(epoch.hour.value == 0)
                #expect(epoch.minute.value == 0)
                #expect(epoch.second.value == 0)

                let components = try Calendar::Calendar.Gregorian.Moment(
                    year: 2024,
                    month: 1,
                    day: 15,
                    hour: 12,
                    minute: 30,
                    second: 0
                )

                let seconds = Calendar.Gregorian.Conversion.seconds(from: components)

                let roundTrip = Calendar::Calendar.Gregorian.Moment(secondsSinceEpoch: Int(seconds))
                #expect(roundTrip.year.rawValue == 2024)
                #expect(roundTrip.month == 1)
                #expect(roundTrip.day == 15)
                #expect(roundTrip.hour.value == 12)
                #expect(roundTrip.minute.value == 30)
                #expect(roundTrip.second.value == 0)
            }

            @Test
            func `Calendar - First-Class Value`() throws {

                let calendar = Calendar.Gregorian.calendar()
                let date = try Calendar.Gregorian.Date(year: 1970, month: .january, day: 1)
                let day = try calendar.day(of: date)
                #expect(day.rawValue == 719_163)
                #expect(try calendar.date(on: day) == date)

                #expect(Calendar.Gregorian.isLeapYear(Calendar.Gregorian.Year(2000)) == true)
                #expect(Calendar.Gregorian.isLeapYear(Calendar.Gregorian.Year(2024)) == true)
                #expect(Calendar.Gregorian.isLeapYear(Calendar.Gregorian.Year(2100)) == false)

                #expect(Calendar.Gregorian.days(in: Calendar.Gregorian.Year(2024))[Int(Calendar.Gregorian.Month(unchecked: 2)) - 1] == 29)
                #expect(Calendar.Gregorian.days(in: Calendar.Gregorian.Year(2023))[Int(Calendar.Gregorian.Month(unchecked: 2)) - 1] == 28)
                #expect(Calendar.Gregorian.days(in: Calendar.Gregorian.Year(2024))[Int(Calendar.Gregorian.Month(unchecked: 1)) - 1] == 31)
            }

            @Test
            func `Epoch - First-Class Value`() {

                let unix = Calendar.Gregorian.Epoch.unix
                let ntp = Calendar.Gregorian.Epoch.ntp
                let gps = Calendar.Gregorian.Epoch.gps

                #expect(unix.referenceDate.year.rawValue == 1970)
                #expect(unix.referenceDate.month == 1)
                #expect(unix.referenceDate.day == 1)

                #expect(ntp.referenceDate.year.rawValue == 1900)
                #expect(ntp.referenceDate.month == 1)
                #expect(ntp.referenceDate.day == 1)

                #expect(gps.referenceDate.year.rawValue == 1980)
                #expect(gps.referenceDate.month == 1)
                #expect(gps.referenceDate.day == 6)

                #expect(unix == Calendar.Gregorian.Epoch.unix)
                #expect(unix != ntp)
                #expect(ntp != gps)
            }
        }
    }
#endif
