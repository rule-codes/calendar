import Calendar
import Optic
import Testing

enum `CalendarCorrespondence Tests` {}

extension `CalendarCorrespondence Tests` {
    @Suite
    private struct `Calendar directions compose through fixed coordinates` {
        @Test
        func `first class directions retain their leaf failure domains`() throws {
            let encode = Calendar.System<String>.Encode { value throws(Calendar.System<String>.Encode.Error) in
                guard value == "origin" else { throw .unsupported }
                return Calendar.Day(rawValue: 0)
            }
            let decode = Calendar.System<String>.Decode { day throws(Calendar.System<String>.Decode.Error) in
                guard day.rawValue == 0 else { throw .unsupported(day) }
                return "origin"
            }
            let calendar = Calendar.System(encode: encode, decode: decode)
            #expect(try encode("origin") == Calendar.Day(rawValue: 0))
            #expect(try decode(Calendar.Day(rawValue: 0)) == "origin")
            #expect(try calendar.encode("origin") == calendar.day(of: "origin"))
            #expect(
                try calendar.decode(Calendar.Day(rawValue: 0)) == calendar.date(on: Calendar.Day(rawValue: 0))
            )
            #expect(throws: Calendar.System<String>.Encode.Error.unsupported) {
                try calendar.encode("missing")
            }
            #expect(throws: Calendar.System<String>.Decode.Error.unsupported(Calendar.Day(rawValue: 1))) {
                try calendar.decode(Calendar.Day(rawValue: 1))
            }
        }

        @Test(arguments: [Int64.min, -1, 0, 1, Int64.max])
        func `calendar correspondences compose through shared fixed coordinates`(rawValue: Int64) throws {
            let source = Calendar.System<Int64>(
                day: { value throws(Calendar.System<Int64>.Encode.Error) in
                    Calendar.Day(rawValue: value)
                },
                date: { day throws(Calendar.System<Int64>.Decode.Error) in day.rawValue }
            )
            let target = Calendar.System<Calendar.Day>(
                day: { day throws(Calendar.System<Calendar.Day>.Encode.Error) in day },
                date: { day throws(Calendar.System<Calendar.Day>.Decode.Error) in day }
            )
            let conversion = source.correspondence.appending(target.correspondence.reversed)
            let result = try conversion.forward(rawValue)
            #expect(result.rawValue == rawValue)
            #expect(try conversion.backward(result) == rawValue)
            #expect(try source.convert(rawValue, to: target) == result)
        }
    }
}
