#if Gregorian
    public import Calendar
    internal import Cardinal
    internal import Difference
    internal import Magnitude
    internal import Polarity
    internal import Tagged
    public import Time
    internal import Translation

    extension Calendar.Gregorian.Conversion {

        public static func instant(
            from local: Calendar.Gregorian.DateTime,
            in zone: Time.Zone = .utc
        ) throws(Error) -> Time.Instant {
            guard let seconds = Int64(exactly: secondsSinceEpoch(from: local)) else { throw .overflow }
            let coordinate = Time.Instant(
                _unchecked: (),
                secondsSinceUnixEpoch: seconds,
                nanosecondFraction: Int32(local.totalNanoseconds)
            )
            do {
                return try coordinate.advanced(exactly: Swift::Duration(attoseconds: -duration(of: zone).attoseconds))
            } catch {
                throw .overflow
            }
        }

        public static func dateTime(
            from instant: Time.Instant,
            in zone: Time.Zone = .utc
        ) throws(Error) -> Calendar.Gregorian.DateTime {
            let local: Time.Instant
            do {
                local = try instant.advanced(exactly: duration(of: zone))
            } catch {
                throw .overflow
            }

            guard let seconds = Int(exactly: local.secondsSinceUnixEpoch) else { throw .overflow }
            return Calendar.Gregorian.DateTime(
                _unchecked: (),
                secondsSinceEpoch: seconds,
                nanoseconds: Int(instant.nanosecondFraction)
            )
        }

        public static func instant(
            from local: Calendar.Gregorian.DateTime,
            in rule: Time.Zone.Rule
        ) throws(Error) -> Time.Instant {
            let coordinate = try instant(from: local)
            do throws(Time.Instant.Error) {
                return try rule.instant(local: coordinate, ambiguous: .earlier, skipped: .later)
            } catch {
                throw .overflow
            }
        }

        private static func duration(of zone: Time.Zone) -> Swift::Duration {
            let offset = zone.offset.underlying
            let magnitude = Int128(offset.magnitude.value.rawValue)
            let seconds = offset.polarity == .negative ? -magnitude : magnitude
            return Swift::Duration(attoseconds: seconds * 1_000_000_000_000_000_000)
        }

    }

    extension Calendar::DateTime where Date == Calendar.Gregorian.Date {
        public func instant(in zone: Time.Zone = .utc) throws(Calendar.Gregorian.Conversion.Error) -> Time.Instant {
            try Calendar.Gregorian.Conversion.instant(from: self, in: zone)
        }

        public func instant(in rule: Time.Zone.Rule) throws(Calendar.Gregorian.Conversion.Error) -> Time.Instant {
            try Calendar.Gregorian.Conversion.instant(from: self, in: rule)
        }

        public init(
            instant: Time.Instant,
            in rule: Time.Zone.Rule
        ) throws(Calendar.Gregorian.Conversion.Error) {
            self = try Calendar.Gregorian.Conversion.dateTime(from: instant, in: rule.offset(at: instant))
        }

        public init(
            instant: Time.Instant,
            in zone: Time.Zone = .utc
        ) throws(Calendar.Gregorian.Conversion.Error) {
            self = try Calendar.Gregorian.Conversion.dateTime(from: instant, in: zone)
        }
    }

    extension Time.Instant {
        public func gregorian(
            in zone: Time.Zone = .utc
        ) throws(Calendar.Gregorian.Conversion.Error) -> Calendar.Gregorian.DateTime {
            try Calendar.Gregorian.Conversion.dateTime(from: self, in: zone)
        }

        public func gregorian(
            in rule: Time.Zone.Rule
        ) throws(Calendar.Gregorian.Conversion.Error) -> Calendar.Gregorian.DateTime {
            try Calendar.Gregorian.Conversion.dateTime(from: self, in: rule.offset(at: self))
        }
    }
#endif
