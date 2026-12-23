#if Gregorian
    public import Calendar

    extension Calendar.Gregorian {

        public enum Unit {
            case hour
            case day
            case week(starting: Calendar.Gregorian.Week.Day)
            case month
            case quarter
            case year
        }
    }

    extension Calendar.Gregorian.Unit: Sendable {}
    extension Calendar.Gregorian.Unit: Equatable {}
    extension Calendar.Gregorian.Unit: Hashable {}
#endif
