#if Gregorian
    public import Calendar

    extension Swift.Int {
        /// The number of `year`, such as 2026.
        public init(_ year: Calendar.Gregorian.Year) {
            self = year.rawValue
        }

        /// The number of `month`, from 1 for January to 12 for December.
        public init(_ month: Calendar.Gregorian.Month) {
            self = month.rawValue
        }

        /// The number of `day` in its month, from 1.
        public init(_ day: Calendar.Gregorian.Month.Day) {
            self = day.rawValue
        }
    }
#endif
