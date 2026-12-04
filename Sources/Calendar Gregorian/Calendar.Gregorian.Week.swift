#if Gregorian
    public import Calendar
    extension Calendar.Gregorian { public enum Week {} }

    extension Calendar.Gregorian {

        public typealias Weekday = Calendar.Gregorian.Week.Day
    }
#endif
