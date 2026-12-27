#if Gregorian && !hasFeature(Embedded)
    public import Calendar

    extension Calendar.Gregorian.Date: Codable {
        private enum CodingKeys: String, CodingKey {
            case year
            case month
            case day
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            let year = try container.decode(Int.self, forKey: .year)
            let month = try container.decode(Int.self, forKey: .month)
            let day = try container.decode(Int.self, forKey: .day)
            do throws(any Swift.Error) {
                try self.init(year: Calendar.Gregorian.Year(rawValue: year), month: Calendar.Gregorian.Month(month), day: day)
            } catch {
                throw DecodingError.dataCorrupted(
                    DecodingError.Context(
                        codingPath: container.codingPath,
                        debugDescription: "\(year)-\(month)-\(day) is not a date of the Gregorian calendar.",
                        underlyingError: error
                    )
                )
            }
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(Int(year), forKey: .year)
            try container.encode(Int(month), forKey: .month)
            try container.encode(Int(day), forKey: .day)
        }
    }
#endif
