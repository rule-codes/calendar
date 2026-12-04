#if Gregorian
    public import Calendar
    public import Time

    extension Time.Instant {
        public init(_ time: Calendar.Gregorian.DateTime) throws(Calendar.Gregorian.Conversion.Error) {
            self = try Calendar.Gregorian.Conversion.instant(from: time)
        }
    }
#endif
