#if Gregorian
    import Calendar
    import Calendar_Gregorian
    import Testing
    import Time

    private func date(_ year: Int, _ month: Calendar.Gregorian.Month, _ day: Int) throws(Calendar.Gregorian.Month.Day.Error) -> Calendar.Gregorian.Date {
        try Calendar.Gregorian.Date(year: Calendar.Gregorian.Year(rawValue: year), month: month, day: day)
    }

    private func midnight(_ year: Int, _ month: Calendar.Gregorian.Month, _ day: Int) throws -> Int64 {
        try Calendar.Gregorian.Moment(year: year, month: month, day: day).instant().seconds
    }

    private func rule(at transition: Int64, from before: Difference, to after: Difference) -> Time.Zone.Rule {
        Time.Zone.Rule { instant in .seconds(instant.seconds < transition ? before : after) }
    }

    private func europe() throws -> Time.Zone.Rule {
        let spring = try midnight(2026, .march, 29) + 3_600
        let autumn = try midnight(2026, .october, 25) + 3_600
        return Time.Zone.Rule { instant in .seconds(spring <= instant.seconds && instant.seconds < autumn ? 7_200 : 3_600) }
    }

    private func next(_ unit: Calendar.Gregorian.Unit, after seconds: Int64, in rule: Time.Zone.Rule) throws -> Int64 {
        try Time.Instant(secondsSinceUnixEpoch: seconds).next(unit, in: rule).seconds
    }

    @Suite struct `Calendar.Gregorian.Unit Tests` {
        @Test func `a date is cut down to the start of each unit`() throws {
            let thursday = try date(2026, .november, 19)
            #expect(try thursday.start(of: .hour) == thursday)
            #expect(try thursday.start(of: .day) == thursday)
            #expect(try thursday.start(of: .week(starting: .monday)) == date(2026, .november, 16))
            #expect(try thursday.start(of: .week(starting: .thursday)) == thursday)
            #expect(try thursday.start(of: .week(starting: .friday)) == date(2026, .november, 13))
            #expect(try thursday.start(of: .month) == date(2026, .november, 1))
            #expect(try thursday.start(of: .quarter) == date(2026, .october, 1))
            #expect(try thursday.start(of: .year) == date(2026, .january, 1))
        }

        @Test func `a date rounds to the nearest start and a tie goes to the later one`() throws {
            #expect(try date(2026, .april, 15).rounded(to: .month) == date(2026, .april, 1))
            #expect(try date(2026, .april, 16).rounded(to: .month) == date(2026, .may, 1))
            #expect(try date(2026, .november, 19).rounded(to: .week(starting: .monday)) == date(2026, .november, 16))
            #expect(try date(2026, .november, 20).rounded(to: .week(starting: .monday)) == date(2026, .november, 23))
            #expect(try date(2026, .november, 20).rounded(to: .quarter) == date(2027, .january, 1))
            #expect(try date(2026, .march, 1).rounded(to: .year) == date(2026, .january, 1))
            #expect(try date(2026, .march, 1).rounded(to: .day) == date(2026, .march, 1))
        }

        @Test func `a moment is cut down and rounded in its own calendar time`() throws {
            let early = try Calendar.Gregorian.Moment(year: 2026, month: .december, day: 31, hour: 23, minute: 29, second: 59, nanosecond: 999)
            let late = try Calendar.Gregorian.Moment(year: 2026, month: .december, day: 31, hour: 23, minute: 30)
            let lastHour = try Calendar.Gregorian.Moment(year: 2026, month: .december, day: 31, hour: 23)
            let newYear = try Calendar.Gregorian.Moment(year: 2027, month: .january, day: 1)
            #expect(try early.start(of: .hour) == lastHour)
            #expect(try early.start(of: .day) == Calendar.Gregorian.Moment(year: 2026, month: .december, day: 31))
            #expect(try early.start(of: .quarter) == Calendar.Gregorian.Moment(year: 2026, month: .october, day: 1))
            #expect(try early.rounded(to: .hour) == lastHour)
            #expect(try late.rounded(to: .hour) == newYear)
            #expect(try late.rounded(to: .day) == newYear)
            let noon = try Calendar.Gregorian.Moment(year: 2026, month: .december, day: 31, hour: 12)
            let morning = try Calendar.Gregorian.Moment(year: 2026, month: .december, day: 31, hour: 11, minute: 59)
            #expect(try noon.rounded(to: .day) == newYear)
            #expect(try morning.rounded(to: .day) == Calendar.Gregorian.Moment(year: 2026, month: .december, day: 31))
        }

        @Test func `the next hour follows the clock through both changes`() throws {
            let rule = try europe()
            let spring = try midnight(2026, .march, 29) + 3_600
            let autumn = try midnight(2026, .october, 25) + 3_600
            #expect(try next(.hour, after: spring - 1_800, in: rule) == spring)
            #expect(try next(.hour, after: spring, in: rule) == spring + 3_600)
            #expect(try next(.hour, after: autumn - 5_400, in: rule) == autumn - 3_600)
            #expect(try next(.hour, after: autumn - 1_800, in: rule) == autumn)
            #expect(try next(.hour, after: autumn + 1_800, in: rule) == autumn + 3_600)
        }

        @Test func `the next day is twenty three or twenty five hours after the start of a changing day`() throws {
            let rule = try europe()
            let short = try next(.day, after: midnight(2026, .march, 28), in: rule)
            #expect(try short == midnight(2026, .march, 29) - 3_600)
            #expect(try next(.day, after: short, in: rule) == short + 23 * 3_600)
            let long = try next(.day, after: midnight(2026, .october, 24), in: rule)
            #expect(try long == midnight(2026, .october, 25) - 7_200)
            #expect(try next(.day, after: long, in: rule) == long + 25 * 3_600)
        }

        @Test func `the next week month quarter and year start at local midnight`() throws {
            let rule = try europe()
            let noon = try midnight(2026, .march, 29) + 43_200
            #expect(try next(.week(starting: .monday), after: noon, in: rule) == midnight(2026, .march, 30) - 7_200)
            #expect(try next(.week(starting: .sunday), after: noon, in: rule) == midnight(2026, .april, 5) - 7_200)
            #expect(try next(.month, after: noon, in: rule) == midnight(2026, .april, 1) - 7_200)
            #expect(try next(.quarter, after: noon, in: rule) == midnight(2026, .april, 1) - 7_200)
            #expect(try next(.year, after: noon, in: rule) == midnight(2027, .january, 1) - 3_600)
        }

        @Test func `every next hour and day around both changes is the first one the clock shows`() throws {
            let rule = try europe()
            for change in try [midnight(2026, .march, 29), midnight(2026, .october, 25)] {
                let steps = stride(from: change - 86_400, through: change + 259_200, by: 900).map(\.self)
                func reads(_ seconds: Int64, multipleOf unit: Int64) throws -> Bool {
                    let moment = try Time.Instant(secondsSinceUnixEpoch: seconds).gregorian(in: rule)
                    return moment.seconds % Int128(unit) == 0
                }
                for step in steps where step < change + 86_400 {
                    let hour = try steps.first { try $0 > step && reads($0, multipleOf: 3_600) }
                    let day = try steps.first { try $0 > step && reads($0, multipleOf: 86_400) }
                    #expect(try next(.hour, after: step, in: rule) == hour)
                    #expect(try next(.day, after: step, in: rule) == day)
                }
            }
        }

        @Test func `a half hour change shortens or repeats half an hour`() throws {
            let spring = try midnight(2026, .october, 4) + 7_200 - 37_800
            let forward = rule(at: spring, from: 37_800, to: 39_600)
            #expect(try next(.hour, after: spring - 900, in: forward) == spring)
            #expect(try next(.hour, after: spring, in: forward) == spring + 1_800)
            let autumn = try midnight(2026, .april, 5) + 7_200 - 39_600
            let backward = rule(at: autumn, from: 39_600, to: 37_800)
            #expect(try next(.hour, after: autumn - 900, in: backward) == autumn + 1_800)
        }

        @Test func `a day after a skipped midnight starts at the transition`() throws {
            let transition = try midnight(2018, .november, 4) + 10_800
            let brazil = rule(at: transition, from: -10_800, to: -7_200)
            #expect(try next(.day, after: transition - 1, in: brazil) == transition)
            #expect(try next(.hour, after: transition - 1, in: brazil) == transition)
            #expect(try next(.day, after: transition, in: brazil) == midnight(2018, .november, 5) + 7_200)
        }

        @Test func `a day whose midnight falls inside a gap starts at the transition`() throws {
            let transition = try midnight(1919, .march, 31) - 1_800
            let toronto = rule(at: transition, from: 0, to: 3_600)
            #expect(try date(1919, .march, 31).start(in: toronto).seconds == transition)
            #expect(try next(.day, after: transition - 1, in: toronto) == transition)
        }

        @Test func `a day that returns after midnight starts once`() throws {
            let transition = try midnight(2026, .november, 1) + 1_800
            let back = rule(at: transition, from: 0, to: -3_600)
            #expect(try next(.day, after: transition + 60, in: back) == midnight(2026, .november, 2) + 3_600)
        }
    }
#endif
