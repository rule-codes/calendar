#if Gregorian
    public import Calendar
    public import Cardinal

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

        internal init(unchecked value: Int) {
            self.rawValue = value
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

        /// The number of days of this month in `year`.
        public func days(in year: Calendar.Gregorian.Year) -> Cardinal {
            Self.days(in: year, month: self)
        }

        /// The number of days of `month` in `year`.
        public static func days(in year: Calendar.Gregorian.Year, month: Calendar.Gregorian.Month) -> Cardinal {
            Cardinal(UInt(Calendar.Gregorian.count(of: month, in: year)))
        }
    }

    extension Calendar.Gregorian.Month {

        public static let january = Self(unchecked: 1)

        public static let february = Self(unchecked: 2)

        public static let march = Self(unchecked: 3)

        public static let april = Self(unchecked: 4)

        public static let may = Self(unchecked: 5)

        public static let june = Self(unchecked: 6)

        public static let july = Self(unchecked: 7)

        public static let august = Self(unchecked: 8)

        public static let september = Self(unchecked: 9)

        public static let october = Self(unchecked: 10)

        public static let november = Self(unchecked: 11)

        public static let december = Self(unchecked: 12)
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
