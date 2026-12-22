#if Gregorian
    import Calendar
    import Calendar_Gregorian
    import Testing

    @Suite
    struct `Ordering Tests` {

        @Test
        func `dates are ordered by year, then month, then day`() throws {
            let dates = [
                try Calendar.Gregorian.Date(year: 2023, month: .december, day: 31),
                try Calendar.Gregorian.Date(year: 2024, month: .january, day: 2),
                try Calendar.Gregorian.Date(year: 2024, month: .january, day: 3),
                try Calendar.Gregorian.Date(year: 2024, month: .february, day: 1),
            ]

            #expect([dates[2], dates[3], dates[0], dates[1]].sorted() == dates)
            #expect(dates[1].day < dates[2].day)
            #expect(dates[1].month < dates[3].month)
            #expect(dates[0].year < dates[1].year)
        }

        @Test
        func `a month and a day of a month equal their numbers from either side`() throws {
            let date = try Calendar.Gregorian.Date(year: 2024, month: .march, day: 7)

            #expect(date.month == 3)
            #expect(3 == date.month)
            #expect(!(date.month == 4))
            #expect(date.day == 7)
            #expect(7 == date.day)
            #expect(!(date.day == 8))
        }

        @Test
        func `a calendar adds a number of days`() throws {
            let calendar = Calendar.Gregorian.calendar()
            let start = try Calendar.Gregorian.Date(year: 2024, month: .february, day: 28)
            let expected = try Calendar.Gregorian.Date(year: 2024, month: .march, day: 1)
            let days: Int64 = 2

            #expect(try calendar.adding(days: days, to: start) == expected)
        }

        @Test
        func `a moment takes a fraction of a second below one second`() throws {
            let moment = try Calendar.Gregorian.Moment(secondsSinceEpoch: 86_400, nanoseconds: 1_002_003)

            #expect(Int(moment.day) == 2)
            #expect(moment.millisecond.value == 1)
            #expect(moment.microsecond.value == 2)
            #expect(moment.nanosecond.value == 3)
            #expect(throws: Calendar.Gregorian.Moment.Error.nanosecondOutOfRange(1_000_000_000)) {
                try Calendar.Gregorian.Moment(secondsSinceEpoch: 0, nanoseconds: 1_000_000_000)
            }
        }
    }
#endif
