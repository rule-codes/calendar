import Calendar
import Foundation
import Testing
import Time

@Suite
struct `Calendar.Day.Time Tests` {

    @Test
    func `a time of day is taken from a moment and put on a date`() throws {
        let time = Calendar.Day.Time(
            hour: try Time::Time.Day.Hour(23),
            minute: try Time::Time.Hour.Minute(20),
            second: try Time::Time.Minute.Second(50),
            millisecond: try Time::Time.Second.Millisecond(520)
        )
        let moment = time.on(1)

        #expect(moment.date == 1)
        #expect(moment.totalNanoseconds == 520_000_000)
        #expect(Calendar.Day.Time(moment) == time)
    }

    @Test
    func `an earlier time of day compares lower`() throws {
        let earlier = Calendar.Day.Time(hour: try Time::Time.Day.Hour(9), minute: try Time::Time.Hour.Minute(59))
        let later = Calendar.Day.Time(hour: try Time::Time.Day.Hour(10), minute: .zero)

        #expect(earlier < later)
    }
}

#if !hasFeature(Embedded)
    extension `Calendar.Day.Time Tests` {

        @Test
        func `a moment keeps its date and time of day in one object`() throws {
            let time = Calendar.Day.Time(
                hour: try Time::Time.Day.Hour(12),
                minute: try Time::Time.Hour.Minute(30),
                nanosecond: try Time::Time.Microsecond.Nanosecond(7)
            )
            let text = String(decoding: try JSONEncoder().encode(time.on(5)), as: UTF8.self)
            let read = try JSONDecoder().decode(Calendar.Moment<Int>.self, from: Data(text.utf8))

            #expect(read.date == 5)
            #expect(Calendar.Day.Time(read) == time)
            #expect(text.contains("\"date\":5"))
            #expect(text.contains("\"hour\":12"))
        }
    }
#endif
