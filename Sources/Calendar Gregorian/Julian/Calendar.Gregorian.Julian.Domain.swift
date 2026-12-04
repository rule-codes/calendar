#if Gregorian
    #if Julian
        public import Calendar

        extension Calendar.Gregorian.Julian {
            /// The tags that tell a Julian day from an offset between two of them.
            public enum Domain {}
        }
    #endif
#endif
