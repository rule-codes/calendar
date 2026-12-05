#if Gregorian
    import Calendar
    import Calendar_Gregorian
    import Foundation
    import Testing

    enum `Calendar::Calendar.Gregorian.Recurrence Tests` {}

    extension `Calendar::Calendar.Gregorian.Recurrence Tests` {
        @Suite
        struct `Calendar::Calendar.Gregorian.Recurrence describes a repeating schedule` {

            @Test
            func `the interval defaults to one`() {
                #expect(Calendar::Calendar.Gregorian.Recurrence(frequency: .weekly).interval == 1)
            }

            @Test(arguments: [Calendar::Calendar.Gregorian.Recurrence.Frequency.daily, .weekly, .monthly, .yearly])
            func `a recurrence round trips through JSON`(_ frequency: Calendar::Calendar.Gregorian.Recurrence.Frequency) throws {
                let recurrence = Calendar::Calendar.Gregorian.Recurrence(frequency: frequency, interval: 3)
                let data = try JSONEncoder().encode(recurrence)
                #expect(try JSONDecoder().decode(Calendar::Calendar.Gregorian.Recurrence.self, from: data) == recurrence)
            }

            @Test
            func `recurrences hash by frequency and interval`() {
                let set: Set = [
                    Calendar::Calendar.Gregorian.Recurrence(frequency: .monthly),
                    Calendar::Calendar.Gregorian.Recurrence(frequency: .monthly, interval: 1),
                    Calendar::Calendar.Gregorian.Recurrence(frequency: .monthly, interval: 2),
                    Calendar::Calendar.Gregorian.Recurrence(frequency: .yearly),
                ]
                #expect(set.count == 3)
            }
        }
    }
#endif
