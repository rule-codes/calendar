#if Dependency
    import Calendar
    import Calendar_Gregorian
    import Dependency

    extension Calendar.Gregorian {
        internal enum Key: Dependency.Key {
        }
    }

    extension Calendar.System: @unchecked Sendable where Date == Calendar.Gregorian.Date {}

    extension Calendar.Gregorian.Key {
        typealias Value = Calendar.System<Calendar.Gregorian.Date>

        static var liveValue: Value { Calendar.Gregorian.calendar() }

        static var testValue: Value { Calendar.Gregorian.calendar() }

        static var previewValue: Value { Calendar.Gregorian.calendar() }
    }
#endif
