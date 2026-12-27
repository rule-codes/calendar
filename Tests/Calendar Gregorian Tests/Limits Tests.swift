#if Gregorian
    import Calendar
    import Calendar_Gregorian
    import Cardinal
    import Difference
    import Magnitude
    import Testing
    import Time

    private typealias Gregorian = Calendar.Gregorian

    @Suite struct `Limits Tests` {}

    extension `Limits Tests` {
        @Test func `adding more months than a year can count throws overflow`() throws {
            let date = try Gregorian.Date(year: 2024, month: .may, day: 31)
            for months in [Int128.min, Int128.max] {
                #expect(throws: Calendar.System<Gregorian.Date>.Error.arithmetic(.overflow)) { try date.adding(months: months) }
                #expect(throws: Calendar.System<Gregorian.Date>.Error.arithmetic(.overflow)) { try date.adding(years: months) }
                #expect(throws: Calendar.System<Gregorian.Date>.Error.arithmetic(.overflow)) { try date.adding(years: months / 12) }
            }
            #expect(throws: Calendar.System<Gregorian.Date>.Error.arithmetic(.overflow)) { try date.adding(months: UInt128.max) }
            #expect(throws: Calendar.System<Gregorian.Date>.Error.arithmetic(.overflow)) { try date.adding(years: UInt128.max) }
        }

        @Test func `a year that does not fit in Int is an error of the moment and of the weekday`() {
            #expect(throws: Gregorian.Moment.Error.yearOutOfRange(.max)) {
                try Gregorian.Moment(year: UInt64.max, month: 1, day: 1, hour: 0, minute: 0, second: 0)
            }
            #expect(throws: Gregorian.Moment.Error.yearOutOfRange(.min)) {
                try Gregorian.Moment(year: Int128.min, month: .january, day: 1)
            }
            #expect(throws: Gregorian.Week.Day.Error.invalidYear(.max)) {
                try Gregorian.Week.Day(year: UInt64.max, month: 1, day: 1)
            }
        }

        @Test func `the next hour after the first instant is found and after the last one throws`() throws {
            let utc = Time.Zone.Rule { _ in .utc }
            let first = Time.Instant(secondsSinceUnixEpoch: .min)
            let last = Time.Instant(secondsSinceUnixEpoch: .max)
            #expect(try first.next(.hour, in: utc).seconds == .min - .min % 3_600)
            #expect(throws: Gregorian.Conversion.Error.overflow) { try last.next(.hour, in: utc) }
            #expect(throws: Gregorian.Conversion.Error.overflow) { try last.next(.day, in: utc) }
            let far = Time.Instant(secondsSinceUnixEpoch: .max / 2)
            #expect(throws: Gregorian.Conversion.Error.overflow) {
                try far.next(.year, in: Time.Zone.Rule { _ in .seconds(9_223_372_036_854_775_807) })
            }
        }

        @Test func `a zone behind by more seconds than Int64 holds keeps its full offset`() throws {
            let behind = Time.Zone.seconds(Difference.negative(Difference.Magnitude(Cardinal(9_223_372_036_854_775_808 as UInt))))
            let day = try Gregorian.Date(year: 1969, month: .december, day: 31)
            let expected: Int64 = 9_223_372_036_854_689_408
            #expect(try day.start(in: Time.Zone.Rule { _ in behind }).seconds == expected)
        }

        @Test func `a change of offset is found between the far ends of the instants`() throws {
            let rule = Time.Zone.Rule { instant in
                switch instant.seconds {
                case ..<0: .seconds(-9_000_000_000_000_000_000)
                case ..<1_000_000_000_000_000_000: .seconds(9_000_000_000_000_000_000)
                default: .utc
                }
            }
            #expect(try Gregorian.Date(year: 1970, month: .january, day: 1).start(in: rule).seconds == 0)
        }

        @Test func `a day that ends before it starts in a rule throws`() throws {
            let noon = try Gregorian.Moment(year: 2026, month: .may, day: 4, hour: 12).instant()
            let leap = Time.Zone.Rule { instant in instant < noon ? .utc : .seconds(432_000) }
            let day = try Gregorian.Date(year: 2026, month: .may, day: 5)
            #expect(throws: Gregorian.Conversion.Error.unordered) { try day.instants(in: leap) }
        }

        @Test func `a moment rounds to the hour in the first and in the last year`() throws {
            let last = try Gregorian.Moment(year: Int.max, month: .december, day: 31, hour: 22, minute: 30)
            #expect(try last.rounded(to: .hour) == Gregorian.Moment(year: Int.max, month: .december, day: 31, hour: 23))
            let first = try Gregorian.Moment(year: Int.min, month: .january, day: 1, minute: 29, second: 59, nanosecond: 999)
            #expect(try first.rounded(to: .hour) == Gregorian.Moment(year: Int.min, month: .january, day: 1))
        }

        @Test(arguments: [Int.min, .min + 1, -1, 0, 1, .max - 1, .max])
        func `seconds of a year agree with checked arithmetic`(_ year: Int) throws {
            let moment = try Gregorian.Moment(year: year, month: .january, day: 1, hour: 23, minute: 59, second: 59)
            let before = Int128(year) - 1
            func floor(_ divisor: Int128) -> Int128 { before / divisor - (before % divisor < 0 ? 1 : 0) }
            let days = before * 365 + floor(4) - floor(100) + floor(400) + 1
            #expect(moment.seconds == (days - 719_163) * 86_400 + 86_399)
        }

        @Test(arguments: [Int64.min, .min + 1, -62_135_596_801, -1, 0, 1, .max - 1, .max])
        func `a moment gives back the seconds and nanoseconds it was made from`(_ seconds: Int64) throws {
            let moment = try Gregorian.Moment(secondsSinceEpoch: seconds, nanoseconds: 123_456_789)
            #expect(moment.seconds == Int128(seconds))
            #expect(moment.millisecond.value == 123)
            #expect(moment.microsecond.value == 456)
            #expect(moment.nanosecond.value == 789)
            #expect(Gregorian.Moment(secondsSinceEpoch: seconds).seconds == Int128(seconds))
        }

        @Test func `a local time or a day whose instant lies past the last one throws overflow`() throws {
            let utc = Time.Zone.Rule { _ in .utc }
            let last = Gregorian.Moment(secondsSinceEpoch: .max)
            #expect(throws: Gregorian.Conversion.Error.overflow) { try last.instant(in: utc) }
            #expect(throws: Gregorian.Conversion.Error.overflow) { try last.date.start(in: utc) }
            let day = try Gregorian.Date(year: Gregorian.Year(rawValue: .max), month: .december, day: 31)
            #expect(throws: Gregorian.Conversion.Error.overflow) { try day.instants(in: utc) }
        }

        @Test func `the months between the first and the last year do not fit in Int`() throws {
            let first = try Gregorian.Date(year: Gregorian.Year(rawValue: .min), month: .january, day: 1)
            let last = try Gregorian.Date(year: Gregorian.Year(rawValue: .max), month: .december, day: 31)
            #expect(throws: Calendar.System<Gregorian.Date>.Error.arithmetic(.overflow)) { try first.months(to: last) }
        }

        @Test func `months are added across the years before zero`() throws {
            let march = try Gregorian.Date(year: -1, month: .march, day: 31)
            #expect(try march.adding(months: 1) == Gregorian.Date(year: -1, month: .april, day: 30))
            #expect(try march.adding(months: -3) == Gregorian.Date(year: -2, month: .december, day: 31))
            #expect(try march.adding(months: 10) == Gregorian.Date(year: 0, month: .january, day: 31))
        }

        @Test func `a typed day of the month is checked against the month it is put in`() throws {
            let last = try Gregorian.Month.Day(31, in: .january, year: 2023)
            #expect(try Gregorian.Date(year: 2023, month: .march, day: last) == Gregorian.Date(year: 2023, month: .march, day: 31 as Int))
            #expect(throws: Gregorian.Month.Day.Error.invalidDay(31, daysInMonth: 28, year: 2023)) {
                try Gregorian.Date(year: 2023, month: .february, day: last)
            }
            let hour = try Time.Day.Hour(9)
            let moment = try Gregorian.Moment(year: 2023, month: .march, day: last, hour: hour)
            #expect(try moment == Gregorian.Moment(year: 2023, month: 3, day: 31, hour: 9, minute: 0, second: 0))
        }

        @Test func `a quarter starts in january april july or october`() throws {
            let starts = try (1...12).map { try Int(Gregorian.Date(year: 2026, month: Gregorian.Month($0), day: 15).start(of: .quarter).month) }
            #expect(starts == [1, 1, 1, 4, 4, 4, 7, 7, 7, 10, 10, 10])
        }

        @Test func `the days of a year are those of its months`() {
            #expect(Gregorian.days(in: 2023) == [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31])
            #expect(Gregorian.days(in: 2024) == [31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31])
        }
    }
#endif
