#if Gregorian
    public import Calendar
    internal import Time

    extension Calendar.Gregorian {
        /// The number of days in the spans the Gregorian calendar repeats over.
        public enum Days {}

        @available(*, deprecated, renamed: "Calendar.Gregorian.Days")
        public typealias TimeConstants = Calendar.Gregorian.Days
    }

    extension Calendar.Gregorian.Days {

        /// The days of a common year.
        public static let common = 365

        /// The days of a leap year.
        public static let leap = 366

        /// The days of four years, one of them a leap year.
        public static let quadrennium = 1461

        /// The days of a hundred years that do not hold a year divisible by 400.
        public static let century = 36524

        /// The days of the 400-year cycle after which the calendar repeats.
        public static let cycle = 146_097
    }

    extension Calendar.Gregorian.Days {

        @available(*, deprecated, message: "use Time.Conversion.secondsPerMinute")
        public static let secondsPerMinute = Time.Conversion.secondsPerMinute

        @available(*, deprecated, message: "use Time.Conversion.secondsPerHour")
        public static let secondsPerHour = Time.Conversion.secondsPerHour

        @available(*, deprecated, message: "use Time.Conversion.secondsPerDay")
        public static let secondsPerDay = Time.Conversion.secondsPerDay

        @available(*, deprecated, renamed: "common")
        public static let daysPerCommonYear = 365

        @available(*, deprecated, renamed: "leap")
        public static let daysPerLeapYear = 366

        @available(*, deprecated, renamed: "quadrennium")
        public static let daysPer4Years = 1461

        @available(*, deprecated, renamed: "century")
        public static let daysPer100Years = 36524

        @available(*, deprecated, renamed: "cycle")
        public static let daysPer400Years = 146_097
    }
#endif
