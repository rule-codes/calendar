#if Gregorian
    public import Calendar
    public import Time

    extension Time.Instant {
        public init(_ time: Calendar.Gregorian.Moment) throws(Calendar.Gregorian.Conversion.Error) {
            self = try Calendar.Gregorian.Conversion.instant(from: time)
        }

        public func gregorian(
            in zone: Time.Zone = .utc
        ) throws(Calendar.Gregorian.Conversion.Error) -> Calendar.Gregorian.Moment {
            try Calendar.Gregorian.Conversion.moment(from: self, in: zone)
        }

        public func gregorian(
            in rule: Time.Zone.Rule
        ) throws(Calendar.Gregorian.Conversion.Error) -> Calendar.Gregorian.Moment {
            try Calendar.Gregorian.Conversion.moment(from: self, in: rule.offset(at: self))
        }
    }

    extension Time.Instant {

        public func next(
            _ unit: Calendar.Gregorian.Unit,
            in rule: Time.Zone.Rule
        ) throws(Calendar.Gregorian.Conversion.Error) -> Time.Instant {
            guard case .hour = unit else { return try nextDate(starting: unit, in: rule) }
            do throws(Time.Instant.Error) {
                return try nextHour(in: rule)
            } catch {
                throw .overflow
            }
        }

        private func nextDate(
            starting unit: Calendar.Gregorian.Unit,
            in rule: Time.Zone.Rule
        ) throws(Calendar.Gregorian.Conversion.Error) -> Time.Instant {
            var date = try gregorian(in: rule).date
            var start = self
            while start <= self {
                do throws(Calendar.System<Calendar.Gregorian.Date>.Error) {
                    date = try date.start(of: unit).following(unit)
                } catch {
                    throw .overflow
                }
                start = try date.start(in: rule)
            }
            return start
        }

        private func nextHour(in rule: Time.Zone.Rule) throws(Time.Instant.Error) -> Time.Instant {
            var current = self
            while true {
                let offset = rule.seconds(at: current)
                let local = try current.advanced(exactly: .seconds(offset))
                let boundary = try Time.Instant(
                    secondsSinceUnixEpoch: local.seconds - Self.remainder(of: local.seconds) + Self.hour,
                    nanosecondFraction: 0
                )
                let candidate = try boundary.advanced(exactly: .seconds(-offset))
                guard rule.offset(at: candidate) != rule.offset(at: current) else { return candidate }
                let change = try rule.change(after: current, through: candidate)
                let reading = try change.advanced(exactly: .seconds(rule.seconds(at: change)))
                if Self.remainder(of: reading.seconds) == 0 || reading > boundary { return change }
                current = change
            }
        }

        private static let hour: Int64 = 3_600

        private static func remainder(of seconds: Int64) -> Int64 {
            let remainder = seconds % hour
            return remainder < 0 ? remainder + hour : remainder
        }
    }
#endif
