#if Gregorian
    public import Calendar
    extension Calendar.Gregorian.Recurrence {

        public enum Frequency {
            case daily
            case weekly
            case monthly
            case yearly
        }
    }

    extension Calendar.Gregorian.Recurrence.Frequency: Sendable {}
    extension Calendar.Gregorian.Recurrence.Frequency: Equatable {}
    extension Calendar.Gregorian.Recurrence.Frequency: Hashable {}

    #if !hasFeature(Embedded)
        extension Calendar.Gregorian.Recurrence.Frequency: Codable {}
    #endif
#endif
