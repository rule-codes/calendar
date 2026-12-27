#if Gregorian
    import Calendar
    import Calendar_Gregorian
    import Testing

    private func date(_ year: Int, _ month: Calendar.Gregorian.Month, _ day: Int) throws(Calendar.Gregorian.Month.Day.Error) -> Calendar.Gregorian.Date {
        try Calendar.Gregorian.Date(year: Calendar.Gregorian.Year(rawValue: year), month: month, day: day)
    }

    @Suite struct `Calendar.Gregorian.Year.Month Tests` {
        @Test func `a year and month has its days and its order`() throws {
            let february = Calendar.Gregorian.Year.Month(year: 2024, month: .february)
            #expect(february.count == 29)
            #expect(try february.first == date(2024, .february, 1))
            #expect(try february.last == date(2024, .february, 29))
            #expect(try Calendar.Gregorian.Year.Month(date(2024, .february, 14)) == february)
            #expect(try february.adding(months: 11) == Calendar.Gregorian.Year.Month(year: 2025, month: .january))
            #expect(try february.adding(months: -2) == Calendar.Gregorian.Year.Month(year: 2023, month: .december))
            #expect(Calendar.Gregorian.Year.Month(year: 2023, month: .december) < february)
        }
    }
#endif
