#if !hasFeature(Embedded)
    extension Calendar.Moment {
        internal enum CodingKeys: String, CodingKey {
            case date
            case hour
            case minute
            case second
            case millisecond
            case microsecond
            case nanosecond
        }
    }
#endif
