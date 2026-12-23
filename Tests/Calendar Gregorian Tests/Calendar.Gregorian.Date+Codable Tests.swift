#if Gregorian
    import Calendar
    import Calendar_Gregorian
    import class Foundation.JSONDecoder
    import class Foundation.JSONEncoder
    import struct Foundation.Data
    import Testing

    @Suite
    struct `Calendar.Gregorian.Date+Codable Tests` {
        @Test
        func `a moment reads back as itself`() throws {
            let moment = Calendar::Calendar.Gregorian.Moment(secondsSinceEpoch: 1_700_000_000)
            let data = try JSONEncoder().encode(moment)
            #expect(try JSONDecoder().decode(Calendar::Calendar.Gregorian.Moment.self, from: data) == moment)
        }

        @Test
        func `a date that does not exist is refused`() {
            #expect(throws: DecodingError.self) {
                try JSONDecoder().decode(
                    Calendar::Calendar.Gregorian.Date.self,
                    from: Data(#"{"year":2025,"month":2,"day":29}"#.utf8)
                )
            }
        }
    }
#endif
