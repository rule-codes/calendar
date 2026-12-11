#if Gregorian
    public import Calendar

    extension Swift.Int {
        public init(_ year: Calendar.Gregorian.Year) {
            self = year.rawValue
        }

        public init(_ month: Calendar.Gregorian.Month) {
            self = month.rawValue
        }

        public init(_ day: Calendar.Gregorian.Month.Day) {
            self = day.rawValue
        }
    }
#endif
