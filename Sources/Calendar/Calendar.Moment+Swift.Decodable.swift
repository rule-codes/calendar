#if !hasFeature(Embedded)
    internal import Cardinal
    internal import Time

    extension Calendar.Moment: Swift::Decodable where Date: Swift::Decodable {
        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            func component<Component>(
                _ key: CodingKeys,
                _ make: (Cardinal) throws -> Component
            ) throws -> Component {
                let number = try container.decode(Int.self, forKey: key)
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
                date: try container.decode(Date.self, forKey: .date),
                hour: try component(.hour) { try Time.Day.Hour($0) },
                minute: try component(.minute) { try Time.Hour.Minute($0) },
                second: try component(.second) { try Time.Minute.Second($0) },
                millisecond: try component(.millisecond) { try Time.Second.Millisecond($0) },
                microsecond: try component(.microsecond) { try Time.Millisecond.Microsecond($0) },
                nanosecond: try component(.nanosecond) { try Time.Microsecond.Nanosecond($0) }
            )
        }
    }
#endif
