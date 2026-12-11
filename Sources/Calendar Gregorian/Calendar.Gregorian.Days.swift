#if Gregorian
    public import Calendar
    internal import Time

    extension Calendar.Gregorian {
        public enum Days {}

        @available(*, deprecated, renamed: "Calendar.Gregorian.Days")
        public typealias TimeConstants = Calendar.Gregorian.Days
    }

    extension Calendar.Gregorian.Days {

        public static let common = 365

        public static let leap = 366

        public static let quadrennium = 1461

        public static let century = 36524

        public static let cycle = 146_097
    }

    extension Calendar.Gregorian.Days {

        @available(*, deprecated, message: "use Time.Conversion.Seconds.minute")
        public static let secondsPerMinute = Time.Conversion.Seconds.minute

        @available(*, deprecated, message: "use Time.Conversion.Seconds.hour")
        public static let secondsPerHour = Time.Conversion.Seconds.hour

        @available(*, deprecated, message: "use Time.Conversion.Seconds.day")
        public static let secondsPerDay = Time.Conversion.Seconds.day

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
