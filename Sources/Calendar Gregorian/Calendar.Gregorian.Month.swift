#if Gregorian
    public import Calendar

    extension Calendar.Gregorian {

        public struct Month {

            public let rawValue: Int

            public init<Value: BinaryInteger>(_ value: Value) throws(Calendar.Gregorian.Month.Error) {
                guard let number = Int(exactly: value), (1...12).contains(number) else {
                    throw Error.invalidMonth(Int(clamping: value))
                }
                self.rawValue = number
            }
        }
    }

    extension Calendar.Gregorian.Month {

        internal init(afterJanuary months: Int) {
            let remainder = months % 12
            self.rawValue = (remainder < 0 ? remainder + 12 : remainder) + 1
        }
    }

    extension Calendar.Gregorian.Month {

        public static func < (lhs: Calendar.Gregorian.Month, rhs: Calendar.Gregorian.Month) -> Bool {
            lhs.rawValue < rhs.rawValue
        }
    }

    extension Calendar.Gregorian.Month {

        public static func == <Value: BinaryInteger>(lhs: Calendar.Gregorian.Month, rhs: Value) -> Bool {
            lhs.rawValue == rhs
        }

        public static func == <Value: BinaryInteger>(lhs: Value, rhs: Calendar.Gregorian.Month) -> Bool {
            lhs == rhs.rawValue
        }
    }

    extension Calendar.Gregorian.Month {

        public static let january = Self(afterJanuary: 0)

        public static let february = Self(afterJanuary: 1)

        public static let march = Self(afterJanuary: 2)

        public static let april = Self(afterJanuary: 3)

        public static let may = Self(afterJanuary: 4)

        public static let june = Self(afterJanuary: 5)

        public static let july = Self(afterJanuary: 6)

        public static let august = Self(afterJanuary: 7)

        public static let september = Self(afterJanuary: 8)

        public static let october = Self(afterJanuary: 9)

        public static let november = Self(afterJanuary: 10)

        public static let december = Self(afterJanuary: 11)
    }

    extension Calendar.Gregorian.Month: RawRepresentable {}
    extension Calendar.Gregorian.Month: Sendable {}
    extension Calendar.Gregorian.Month: Equatable {}
    extension Calendar.Gregorian.Month: Hashable {}
    extension Calendar.Gregorian.Month: Comparable {}

    extension Calendar.Gregorian.Month {
        public init?(rawValue: Int) {
            do { try self.init(rawValue) } catch { return nil }
        }
    }
#endif
