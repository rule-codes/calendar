#if Dependency
    import Calendar
    import Calendar_Dependency
    import Calendar_Gregorian
    import Dependency_Test_Support
    import Standard_Library_Extensions_Test_Support
    import Testing

    extension Calendar {
        @Suite(.dependencies, .hang)
        struct Dependency {
            @Suite struct Unit {}
        }
    }

    extension Calendar.Dependency.Unit {

        @Test
        func `test mode resolves the Gregorian calendar`() throws {
            let date = try Calendar.Gregorian.Date(year: 2024, month: .february, day: 29)
            let roundTrip = withDependencies(mode: .test) { () -> Calendar.Gregorian.Date? in
                @Dependency(\.calendar) var calendar
                do {
                    let calendar = calendar()
                    return try calendar.date(on: calendar.day(of: date))
                } catch {
                    return nil
                }
            }
            #expect(roundTrip == date)
        }

        @Test(arguments: [true, false])
        func `the live and the preview calendar are Gregorian`(live: Bool) throws {
            let date = try Calendar.Gregorian.Date(year: 2024, month: .february, day: 29)
            let roundTrip = withDependencies(mode: live ? .live : .preview) { () -> Calendar.Gregorian.Date? in
                @Dependency(\.calendar) var calendar
                do {
                    let calendar = calendar()
                    return try calendar.date(on: calendar.day(of: date))
                } catch {
                    return nil
                }
            }
            #expect(roundTrip == date)
        }

        @Test
        func `an overriding calendar is read`() throws {
            let expected = try Calendar.Gregorian.Date(year: 2000, month: .january, day: 1)
            let date = withDependencies {
                $0.calendar = .init {
                    Calendar.System<Calendar.Gregorian.Date>(
                        day: { _ throws(Calendar.System<Calendar.Gregorian.Date>.Encode.Error) in Calendar.Day(rawValue: 0) },
                        date: { day throws(Calendar.System<Calendar.Gregorian.Date>.Decode.Error) in
                            do throws(Calendar.Gregorian.Month.Day.Error) {
                                return try Calendar.Gregorian.Date(year: 2000, month: .january, day: 1)
                            } catch {
                                throw .unsupported(day)
                            }
                        }
                    )
                }
            } operation: { () -> Calendar.Gregorian.Date? in
                @Dependency(\.calendar) var calendar
                do {
                    return try calendar().date(on: Calendar.Day(rawValue: 5))
                } catch {
                    return nil
                }
            }
            #expect(date == expected)
        }
    }
#endif
