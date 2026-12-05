#if Gregorian
    public import Calendar
    public import Cardinal
    extension Calendar.Gregorian {

        public struct Recurrence {
            public var frequency: Frequency
            public var interval: Int = 1

            /// A recurrence every `interval` periods of `frequency`.
            public init(frequency: Frequency, interval: Cardinal = 1) {
                self.frequency = frequency
                self.interval = Int(clamping: interval)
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
