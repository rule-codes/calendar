#if Gregorian
    public import Calendar
    extension Calendar.Gregorian {

        public struct Recurrence {
            public var frequency: Frequency
            public var interval: Int = 1

            public init(frequency: Frequency, interval: Int = 1) {
                self.frequency = frequency
                self.interval = interval
            }
        }
    }

    extension Calendar.Gregorian.Recurrence: Sendable {}
    extension Calendar.Gregorian.Recurrence: Equatable {}
    extension Calendar.Gregorian.Recurrence: Hashable {}

    #if !hasFeature(Embedded)
        extension Calendar.Gregorian.Recurrence: Codable {}
    #endif
#endif
