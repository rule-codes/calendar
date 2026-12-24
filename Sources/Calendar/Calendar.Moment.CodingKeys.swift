#if !hasFeature(Embedded)
    extension Calendar.Moment {
        internal enum CodingKeys: String, CodingKey {
            case date
        }
    }
#endif
