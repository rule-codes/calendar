import Calendar
import Testing

enum `Calendar error Tests` {}

extension `Calendar error Tests` {
    @Suite struct `Calendar conversion preserves nested error payloads` {
        @Test(arguments: [Int64.min, -1, 0, 1, Int64.max])
        func `target decode failures retain the unsupported coordinate at the source boundary`(
            rawValue: Int64
        ) {
            let source = Calendar.System<DayNumber>(
                dayNumber: { day throws(Calendar.System<DayNumber>.Encode.Error) in day },
                date: { day throws(Calendar.System<DayNumber>.Decode.Error) in day }
            )
            let target = Calendar.System<String>(
                dayNumber: { _ throws(Calendar.System<String>.Encode.Error) in throw .unsupported },
                date: { day throws(Calendar.System<String>.Decode.Error) in throw .unsupported(day) }
            )
            let day = DayNumber(rawValue: rawValue)
            #expect(throws: Calendar.System<String>.Decode.Error.unsupported(day)) { try target.date(on: day) }
            #expect(throws: Calendar.System<DayNumber>.Error.decode(.unsupported(day))) {
                try source.convert(day, to: target)
            }
        }

        @Test func `source encoding failures keep their owning error domain`() {
            let source = Calendar.System<String>(
                dayNumber: { _ throws(Calendar.System<String>.Encode.Error) in throw .unsupported },
                date: { day throws(Calendar.System<String>.Decode.Error) in throw .unsupported(day) }
            )
            let target = Calendar.System<DayNumber>(
                dayNumber: { day throws(Calendar.System<DayNumber>.Encode.Error) in day },
                date: { day throws(Calendar.System<DayNumber>.Decode.Error) in day }
            )
            #expect(throws: Calendar.System<String>.Error.encode(.unsupported)) {
                try source.convert("unsupported", to: target)
            }
        }
    }
}
