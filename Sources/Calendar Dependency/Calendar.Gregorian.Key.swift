#if Dependency
    import Calendar
    import Calendar_Gregorian
    import Dependency

    extension Calendar.Gregorian {
        internal enum Key: Dependency.Key {
        }
    }

    extension Calendar.Gregorian.Key {
        typealias Value = Calendar.System<Calendar.Gregorian.Date>.Source

        static var liveValue: Value { Value(Calendar.Gregorian.calendar) }
    }
#endif
