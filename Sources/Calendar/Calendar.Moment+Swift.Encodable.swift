#if !hasFeature(Embedded)
    extension Calendar.Moment: Swift::Encodable where Date: Swift::Encodable {
        public func encode(to encoder: any Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(date, forKey: .date)
            try Calendar.Day.Time(self).encode(to: encoder)
        }
    }
#endif
