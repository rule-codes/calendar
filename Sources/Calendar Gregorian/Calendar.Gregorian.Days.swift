#if Gregorian
    public import Calendar
    internal import Time

    extension Calendar.Gregorian {
        public enum Days {}
    }

    extension Calendar.Gregorian.Days {

        public static let common = 365

        public static let leap = 366

        public static let quadrennium = 1461

        public static let century = 36524

        public static let cycle = 146_097
    }
#endif
