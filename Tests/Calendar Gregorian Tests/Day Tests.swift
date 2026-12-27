#if Gregorian
    import Calendar
    import Calendar_Gregorian
    import Cardinal
    import Difference
    import Magnitude
    import Tagged
    import Testing
    import Time

    @Suite struct `Day Tests` {
        @Test func `known fixed day anchors`() throws {
            let calendar = Calendar.Gregorian.calendar()
            let anchors: [(Int, Calendar.Gregorian.Month, Int, Int64)] = [
                (0, .january, 1, -365), (0, .december, 31, 0), (1, .january, 1, 1),
                (1969, .december, 31, 719_162), (1970, .january, 1, 719_163),
                (2000, .january, 1, 730_120),
            ]
            for (year, month, day, ordinal) in anchors {
                let date = try Calendar.Gregorian.Date(year: .init(rawValue: year), month: month, day: day)
                #expect(try calendar.day(of: date).rawValue == ordinal)
                #expect(try calendar.date(on: Calendar.Day(rawValue: ordinal)) == date)
            }
        }

        @Test func `inverse across a complete four hundred year cycle`() throws {
            let calendar = Calendar.Gregorian.calendar()
            try (Int64(-146_097)...0).forEach { value in
                let day = Calendar.Day(rawValue: value)
                let date = try calendar.date(on: day)
                #expect(try calendar.day(of: date) == day)
            }
        }

        @Test(arguments: [Int64.min, -1, 0, 1, Int64.max])
        func `coordinate endpoints round trip`(value: Int64) throws {
            let calendar = Calendar.System<Calendar.Gregorian.Date>.gregorian()
            let day = Calendar.Day(rawValue: value)
            #expect(try calendar.day(of: calendar.date(on: day)) == day)
        }

        @Test func `dates outside coordinate range report failure`() throws {
            let calendar = Calendar.Gregorian.calendar()
            for year in [Int.min, Int.max] {
                let date = try Calendar.Gregorian.Date(year: .init(rawValue: year), month: .january, day: 1)
                #expect(throws: Calendar.System<Calendar.Gregorian.Date>.Encode.Error.unsupported) { try calendar.day(of: date) }
            }
        }

        @Test func `day arithmetic crosses month and leap boundaries`() throws {
            let calendar = Calendar.Gregorian.calendar()
            let february = try Calendar.Gregorian.Date(year: 2024, month: .february, day: 28)
            let march = try Calendar.Gregorian.Date(year: 2024, month: .march, day: 1)
            #expect(try calendar.adding(days: 2, to: february) == march)
            #expect(try calendar.distance(from: february, to: march).underlying == Difference(2))
            let identity = Calendar.System<Calendar.Day>(
                day: { current throws(Calendar.System<Calendar.Day>.Encode.Error) in current },
                date: { current throws(Calendar.System<Calendar.Day>.Decode.Error) in current }
            )
            #expect(try identity.convert(calendar.convert(march, to: identity), to: calendar) == march)
        }

        @Test(arguments: [Int64.min, Int64.max])
        func `unix endpoint round trips after coordinate composition`(seconds: Int64) throws {
            let instant = try Time.Instant(secondsSinceUnixEpoch: seconds, nanosecondFraction: 123_456_789)
            #expect(try Time.Instant(Calendar.Gregorian.Moment(instant)) == instant)
        }

        @Test func `full coordinate distance remains a representable typed displacement`() throws {
            let minimum = Calendar.Day(rawValue: .min)
            let maximum = Calendar.Day(rawValue: .max)
            let distance = minimum.distance(to: maximum)
            #expect(distance.underlying.magnitude.value.rawValue == UInt.max)
            #expect(try minimum.advanced(by: distance) == maximum)
            #expect(try maximum.advanced(by: .init(_unchecked: -distance.underlying)) == minimum)

            let calendar = Calendar.Gregorian.calendar()
            let first = try calendar.date(on: minimum)
            let last = try calendar.date(on: maximum)
            #expect(try calendar.distance(from: first, to: last) == distance)
            #expect(try calendar.adding(days: distance, to: first) == last)
        }
    }
#endif
