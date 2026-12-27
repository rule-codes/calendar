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

    @Test
    func `times within one second compare by their nanoseconds`() throws {
        let earlier = Calendar.Day.Time(hour: .zero, minute: .zero, microsecond: try Time::Time.Millisecond.Microsecond(999))
        let later = Calendar.Day.Time(hour: .zero, minute: .zero, millisecond: try Time::Time.Second.Millisecond(1))

        #expect(earlier.totalNanoseconds == 999_000)
        #expect(earlier < later)
        #expect(!(later < earlier))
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

        @Test
        func `a number outside a unit is refused with its place and its reason`() throws {
            let text = #"{"hour":24,"minute":0,"second":0,"millisecond":0,"microsecond":0,"nanosecond":0}"#
            let error = try #require(throws: DecodingError.self) { try JSONDecoder().decode(Calendar.Day.Time.self, from: Data(text.utf8)) }
            guard case .dataCorrupted(let context) = error else {
                Issue.record(error)
                return
            }
            #expect(context.codingPath.map(\.stringValue) == ["hour"])
            #expect(context.debugDescription == "24 is not a hour.")
            #expect(context.underlyingError is Time::Time.Day.Hour.Error)
        }
    }
#endif
