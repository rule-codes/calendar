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
#endif
