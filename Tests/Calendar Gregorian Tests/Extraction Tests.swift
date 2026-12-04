#if Gregorian
    import Calendar
    import Calendar_Gregorian
    import Foundation
    import Testing
    import Time

    @Suite struct `Extraction Tests` {
        @Test func `a day cannot carry validity from another month`() throws {
            let day = try Calendar::Calendar.Gregorian.Month.Day(31, in: .january, year: 2024)
            #expect(throws: Calendar::Calendar.Gregorian.Month.Day.Error.self) {
                try Calendar::Calendar.Gregorian.Date(year: 2024, month: .february, day: day)
            }
            #expect(throws: Calendar::Calendar.Gregorian.Month.Day.Error.self) {
                try Calendar::Calendar.Gregorian.Moment(year: 2024, month: .february, day: day)
            }
            let leapDay = try Calendar::Calendar.Gregorian.Month.Day(29, in: .february, year: 2024)
            #expect(throws: Calendar::Calendar.Gregorian.Month.Day.Error.self) {
                try Calendar::Calendar.Gregorian.Date(year: 2023, month: .february, day: leapDay)
            }
        }

        @Test func `every named epoch and custom reference survives`() throws {
            let origins: [(Calendar::Calendar.Gregorian.Epoch, Int, Int, Int)] = [
                (.unix, 1970, 1, 1), (.ntp, 1900, 1, 1), (.gps, 1980, 1, 6),
                (.tai, 1958, 1, 1), (.windows, 1601, 1, 1), (.appleAbsolute, 2001, 1, 1),
            ]
            for (epoch, year, month, day) in origins {
                #expect(epoch.referenceDate.year.rawValue == year)
                #expect(epoch.referenceDate.month.rawValue == month)
                #expect(epoch.referenceDate.day.rawValue == day)
                #expect(epoch == Time.Epoch(referenceDate: epoch.referenceDate))
            }
            let reference = try Calendar::Calendar.Gregorian.Moment(
                year: 2024,
                month: 2,
                day: 29,
                hour: 12,
                minute: 30,
                second: 15,
                millisecond: 123,
                microsecond: 456,
                nanosecond: 789
            )
            let epoch = Time.Epoch(referenceDate: reference)
            #expect(epoch.referenceDate == reference)
        }

        @Test(arguments: [Int64(-1), 0, 1, 1_704_067_200])
        func `fractional instant and encoding round trip`(seconds: Int64) throws {
            let instant = try Time.Instant(secondsSinceUnixEpoch: seconds, nanosecondFraction: 123_456_789)
            let civil = Calendar::Calendar.Gregorian.Moment(instant)
            #expect(try Time.Instant(civil) == instant)
            #expect(civil.millisecond.value == 123)
            #expect(civil.microsecond.value == 456)
            #expect(civil.nanosecond.value == 789)
            let encoder = JSONEncoder()
            encoder.outputFormatting = .sortedKeys
            #expect(try encoder.encode(Time.Instant(civil)) == encoder.encode(instant))
            #expect(try Calendar::Calendar.Gregorian.Moment(JSONDecoder().decode(Time.Instant.self, from: encoder.encode(Time.Instant(civil)))) == civil)
        }

        @Test func `weekday uses the gregorian day coordinate across negative years`() throws {
            let last = try Calendar::Calendar.Gregorian.Moment(year: -497, month: 12, day: 31, hour: 0, minute: 0, second: 0)
            let next = Calendar::Calendar.Gregorian.Moment(secondsSinceEpoch: Int(last.seconds) + Time.Conversion.secondsPerDay)
            let week: [Calendar::Calendar.Gregorian.Week.Day] = [.sunday, .monday, .tuesday, .wednesday, .thursday, .friday, .saturday]
            let index = try #require(week.firstIndex(of: last.weekday))
            #expect(next.weekday == week[(index + 1) % 7])
            #expect(Calendar::Calendar.Gregorian.Moment(secondsSinceEpoch: Int(last.seconds) + 7 * Time.Conversion.secondsPerDay).weekday == last.weekday)
        }
    }

    extension `Extraction Tests` {
        @Test func `raw month construction uses the joint validation boundary`() throws {
            try (-1...14).forEach { (value: Int) throws in
                let month = Calendar::Calendar.Gregorian.Month(rawValue: value)
                if (1...12).contains(value) {
                    #expect(month == (try Calendar::Calendar.Gregorian.Month(value)))
                } else {
                    #expect(month == nil)
                    #expect(throws: Calendar::Calendar.Gregorian.Month.Error.invalidMonth(value)) { try Calendar::Calendar.Gregorian.Month(value) }
                }
            }
        }
    }
#endif
