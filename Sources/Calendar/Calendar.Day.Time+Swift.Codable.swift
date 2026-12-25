#if !hasFeature(Embedded)
    internal import Cardinal
    internal import Time

    extension Calendar.Day.Time: Swift::Codable {
        private enum CodingKeys: String, CodingKey {
            case hour
            case minute
            case second
            case millisecond
            case microsecond
            case nanosecond
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            func component<Component, Failure: Swift.Error>(
                _ key: CodingKeys,
                _ number: Int,
                _ make: (Cardinal) throws(Failure) -> Component
            ) throws(DecodingError) -> Component {
                do throws(any Swift.Error) {
                    return try make(Cardinal(number))
                } catch {
                    throw DecodingError.dataCorrupted(
                        DecodingError.Context(
                            codingPath: container.codingPath + [key],
                            debugDescription: "\(number) is not a \(key.stringValue).",
                            underlyingError: error
                        )
                    )
                }
            }
            self.init(
                hour: try component(.hour, container.decode(Int.self, forKey: .hour)) { try Time::Time.Day.Hour($0) },
                minute: try component(.minute, container.decode(Int.self, forKey: .minute)) { try Time::Time.Hour.Minute($0) },
                second: try component(.second, container.decode(Int.self, forKey: .second)) { try Time::Time.Minute.Second($0) },
                millisecond: try component(.millisecond, container.decode(Int.self, forKey: .millisecond)) { try Time::Time.Second.Millisecond($0) },
                microsecond: try component(.microsecond, container.decode(Int.self, forKey: .microsecond)) { try Time::Time.Millisecond.Microsecond($0) },
                nanosecond: try component(.nanosecond, container.decode(Int.self, forKey: .nanosecond)) { try Time::Time.Microsecond.Nanosecond($0) }
            )
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(hour.value, forKey: .hour)
            try container.encode(minute.value, forKey: .minute)
            try container.encode(second.value, forKey: .second)
            try container.encode(millisecond.value, forKey: .millisecond)
            try container.encode(microsecond.value, forKey: .microsecond)
            try container.encode(nanosecond.value, forKey: .nanosecond)
        }
    }
#endif
