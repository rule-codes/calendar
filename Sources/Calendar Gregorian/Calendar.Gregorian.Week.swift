#if Gregorian
    public import Calendar

    extension Calendar.Gregorian { public enum Week {} }

    extension Calendar.Gregorian {
        @available(*, deprecated, renamed: "Calendar.Gregorian.Week.Day")
        public typealias Weekday = Calendar.Gregorian.Week.Day
    }
#endif
