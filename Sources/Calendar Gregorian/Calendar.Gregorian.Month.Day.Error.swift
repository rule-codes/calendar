#if Gregorian
    public import Calendar
    extension Calendar.Gregorian.Month.Day {
        public enum Error {

            case invalidDay(Int, daysInMonth: Int, year: Calendar.Gregorian.Year)
        }
    }

    extension Calendar.Gregorian.Month.Day.Error: Swift::Error {}
    extension Calendar.Gregorian.Month.Day.Error: Swift::Hashable {}
#endif
