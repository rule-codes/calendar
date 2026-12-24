#if !hasFeature(Embedded)
    extension Calendar.Moment: Swift::Decodable where Date: Swift::Decodable {
        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            let date = try container.decode(Date.self, forKey: .date)
            self = try Calendar.Day.Time(from: decoder).on(date)
        }
    }
#endif
