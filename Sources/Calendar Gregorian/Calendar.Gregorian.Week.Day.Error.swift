#if Gregorian
    public import Calendar
    extension Calendar.Gregorian.Week.Day {

        public enum Error {

            case invalidYear(Int)

            case invalidMonth(Int)

            case invalidDay(Int, month: Int, year: Int)
        }
    }

    extension Calendar.Gregorian.Week.Day.Error: Swift::Error {}
    extension Calendar.Gregorian.Week.Day.Error: Swift::Hashable {}
#endif
