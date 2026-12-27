#if Gregorian
    public import Calendar
    extension Calendar.Gregorian.Conversion {

        public enum Error: Swift::Error, Hashable {

            case overflow
            case unordered
        }
    }
#endif
