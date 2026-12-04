#if Gregorian
    public import Calendar

    extension Calendar::Calendar.System where Date == Calendar.Gregorian.Date {
        public static func gregorian() -> sending Self { Calendar.Gregorian.calendar() }
    }
#endif
