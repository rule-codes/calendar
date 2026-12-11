#if Gregorian
    #if Julian
        public import Calendar

        extension Calendar.Gregorian.Julian {
            public enum Domain {}
        }
    #endif
#endif
