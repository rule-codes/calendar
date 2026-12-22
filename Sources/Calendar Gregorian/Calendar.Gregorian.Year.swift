#if Gregorian
    public import Calendar
    extension Calendar.Gregorian {

        public struct Year {

            public let rawValue: Int

            public init(rawValue: Int) {
                self.rawValue = rawValue
            }
        }
    }

    extension Calendar.Gregorian.Year {

        public static func < (lhs: Calendar.Gregorian.Year, rhs: Calendar.Gregorian.Year) -> Bool {
            lhs.rawValue < rhs.rawValue
        }
    }

    extension Calendar.Gregorian.Year: ExpressibleByIntegerLiteral {

        public init(integerLiteral value: Int) {
            self.init(rawValue: value)
        }
    }

    extension Calendar.Gregorian.Year: RawRepresentable {}
    extension Calendar.Gregorian.Year: Sendable {}
    extension Calendar.Gregorian.Year: Equatable {}
    extension Calendar.Gregorian.Year: Hashable {}
    extension Calendar.Gregorian.Year: Comparable {}

    extension Calendar.Gregorian.Year: CustomStringConvertible {
        public var description: String { rawValue.description }
    }

    extension Calendar.Gregorian.Year {
        public init<Value: BinaryInteger>(_ value: Value) { self.init(rawValue: Int(value)) }
    }

    extension Calendar.Gregorian.Year {

        public var isLeapYear: Bool {
            Self.isLeapYear(self)
        }

        public static func isLeapYear(_ year: Calendar.Gregorian.Year) -> Bool {
            Calendar.Gregorian.isLeapYear(year)
        }
    }
#endif
