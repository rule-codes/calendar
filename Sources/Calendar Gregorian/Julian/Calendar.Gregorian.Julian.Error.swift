#if Gregorian
    #if Julian
        public import Calendar

        extension Calendar.Gregorian.Julian {
            public enum Error: Swift::Error, Equatable {
                case nonfinite
                case unrepresentable
                case invalidCalendar
            }
        }
    #endif
#endif
