#if Gregorian
    public import Calendar
    extension Calendar.Gregorian {

        public struct Month {

            public let rawValue: Int

            public init(_ value: Int) throws(Calendar.Gregorian.Month.Error) {
                guard (1...12).contains(value) else {
                    throw Error.invalidMonth(value)
                }
                self.rawValue = value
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

        public static func == (lhs: Calendar.Gregorian.Month, rhs: Int) -> Bool {
            lhs.rawValue == rhs
        }

        public static func == (lhs: Int, rhs: Calendar.Gregorian.Month) -> Bool {
            lhs == rhs.rawValue
        }
    }

    extension Calendar.Gregorian.Month {

        public func days(in year: Calendar.Gregorian.Year) -> Int {
            Self.days(in: year, month: self)
        }

        public static func days(in year: Calendar.Gregorian.Year, month: Calendar.Gregorian.Month) -> Int {
            Calendar.Gregorian.daysInMonth(year, month)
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
