#if Gregorian
    public import Calendar
    extension Calendar.Gregorian.Week {

        public enum Day {
            case sunday
            case monday
            case tuesday
            case wednesday
            case thursday
            case friday
            case saturday
        }
    }

    extension Calendar.Gregorian.Week.Day: Sendable {}
    extension Calendar.Gregorian.Week.Day: Equatable {}
    extension Calendar.Gregorian.Week.Day: Hashable {}
    extension Calendar.Gregorian.Week.Day: CaseIterable {}
#endif
