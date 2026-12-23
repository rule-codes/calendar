#if Gregorian
    public import Calendar
    extension Calendar.Gregorian.Month {

        public enum Error {

            case invalidMonth(Int)
        }
    }

    extension Calendar.Gregorian.Month.Error: Swift::Error {}
    extension Calendar.Gregorian.Month.Error: Swift::Hashable {}
#endif
