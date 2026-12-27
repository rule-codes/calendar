#if Gregorian
    import Calendar
    import Calendar_Gregorian
    import Testing

    private func date(_ year: Int, _ month: Calendar.Gregorian.Month, _ day: Int) throws(Calendar.Gregorian.Month.Day.Error) -> Calendar.Gregorian.Date {
        try Calendar.Gregorian.Date(year: Calendar.Gregorian.Year(rawValue: year), month: month, day: day)
    }

    private func dates(
        from first: Calendar.Gregorian.Date,
        through last: Calendar.Gregorian.Date
    ) throws -> [Calendar.Gregorian.Date] {
        var result = [first]
        var current = first
        while current < last {
            current = try current + Calendar.Gregorian.Day(1)
            result.append(current)
        }
        return result
    }

    @Suite struct `Calendar.Gregorian.Date Tests` {
        @Test func `months and days left over add up to the end date for every pair`() throws {
            let stretch = try dates(from: date(2023, .december, 1), through: date(2025, .march, 31))
            var failures: [String] = []
            for start in stretch {
                for end in stretch {
                    let difference = try start.months(to: end)
                    let whole = try start.adding(months: difference.months)
                    let further = try start.adding(months: difference.months + (start <= end ? 1 : -1))
                    let holds =
                        try whole + difference.days == end
                        && (start <= end ? whole <= end && end < further : end <= whole && further < end)
                        && (difference.months == 0 || (difference.months > 0) == (start < end))
                    if !holds { failures.append("\(start) \(end)") }
                }
            }
            #expect(failures.isEmpty)
        }

        @Test func `years and days left over add up to the end date for every pair`() throws {
            let stretch = try dates(from: date(2023, .december, 1), through: date(2025, .march, 31))
            var failures: [String] = []
            for start in stretch {
                for end in stretch {
                    let difference = try start.years(to: end)
                    let whole = try start.adding(years: difference.years)
                    let further = try start.adding(years: difference.years + (start <= end ? 1 : -1))
                    let holds =
                        try whole + difference.days == end
                        && (start <= end ? whole <= end && end < further : end <= whole && further < end)
                        && (difference.years == 0 || (difference.years > 0) == (start < end))
                    if !holds { failures.append("\(start) \(end)") }
                }
            }
            #expect(failures.isEmpty)
        }

        @Test func `the end of a month counts as a whole month where adding clamps to it`() throws {
            let forward = try date(2024, .january, 31).months(to: date(2024, .february, 29))
            #expect(forward.months == 1)
            #expect(forward.days == Calendar.Gregorian.Day(0))
            let short = try date(2024, .january, 31).months(to: date(2024, .february, 28))
            #expect(short.months == 0)
            #expect(short.days == Calendar.Gregorian.Day(28))
            let backward = try date(2024, .march, 31).months(to: date(2024, .february, 29))
            #expect(backward.months == -1)
            #expect(backward.days == Calendar.Gregorian.Day(0))
            let leap = try date(2024, .february, 29).years(to: date(2025, .march, 1))
            #expect(leap.years == 1)
            #expect(leap.days == Calendar.Gregorian.Day(1))
        }
    }
#endif
