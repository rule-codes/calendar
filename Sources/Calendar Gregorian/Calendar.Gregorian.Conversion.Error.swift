#if Gregorian
    public import Calendar
    extension Calendar.Gregorian.Conversion {

        public enum Error: Swift::Error, Hashable, Sendable {

            case overflow
        }
    }
#endif
