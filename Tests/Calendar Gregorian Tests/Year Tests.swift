#if Gregorian
    import Calendar
    import Calendar_Gregorian
    import Testing

    @Suite struct `Year Tests` {
        @Test func `a year prints as its number`() {
            #expect("\(Calendar.Gregorian.Year(2027))" == "2027")
        }
    }
#endif
