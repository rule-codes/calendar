#if Gregorian
    #if Julian
        public import Calendar

        extension Calendar.Gregorian.Julian.Domain {
            public enum Day {}
        }
    #endif
#endif
