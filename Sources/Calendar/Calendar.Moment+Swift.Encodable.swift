#if !hasFeature(Embedded)
    extension Calendar.Moment: Swift::Encodable where Date: Swift::Encodable {
        public func encode(to encoder: any Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(date, forKey: .date)
            try container.encode(hour.value, forKey: .hour)
            try container.encode(minute.value, forKey: .minute)
            try container.encode(second.value, forKey: .second)
            try container.encode(millisecond.value, forKey: .millisecond)
            try container.encode(microsecond.value, forKey: .microsecond)
            try container.encode(nanosecond.value, forKey: .nanosecond)
        }
    }
#endif
