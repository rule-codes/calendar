#if Gregorian
    #if Julian
        public import Tagged
        public import Calendar
        public import Time

        extension Calendar.Gregorian {
            /// Julian days begin at noon UTC. Unix midnight is JD 2440587.5;
            /// day number 1 (Calendar.Gregorian 0001-01-01 midnight) is JD 1721425.5.
            /// Tagged Double storage preserves day/offset identity, not nanosecond precision.
            public enum Julian {}
        }

        extension Calendar.Gregorian.Julian {
            public typealias Day = Tagged<Domain.Day, Double>
            public typealias Offset = Tagged<Domain.Offset, Double>

            @available(*, deprecated, renamed: "Calendar.Gregorian.Julian.Domain.Day")
            public typealias DayDomain = Domain.Day
            @available(*, deprecated, renamed: "Calendar.Gregorian.Julian.Domain.Offset")
            public typealias OffsetDomain = Domain.Offset
        }

        extension Tagged where Tag == Calendar.Gregorian.Julian.Domain.Day, Underlying == Double {
            public static var unixEpoch: Self { .init(_unchecked: 2_440_587.5) }
            public static var j2000: Self { .init(_unchecked: 2_451_545.0) }
            public static var zero: Self { .init(_unchecked: 0) }
            public var modified: Double { underlying - 2_400_000.5 }

            /// The Julian day of `instant`.
            public static func from(_ instant: Time.Instant) -> Self {
                .init(
                    _unchecked: 2_440_587.5 + Double(instant.secondsSinceUnixEpoch) / 86400
                        + Double(instant.nanosecondFraction) / 86_400_000_000_000
                )
            }

            @available(*, deprecated, message: "rewrite: .from($0)")
            public init(_ instant: Time.Instant) {
                self = .from(instant)
            }

            /// The Julian day of `dateTime`, which must be a valid Gregorian moment.
            public static func from(_ dateTime: Calendar.Gregorian.Moment) throws(Calendar.Gregorian.Julian.Error) -> Self {
                do {
                    _ = try Calendar.Gregorian.Moment(
                        year: Int(dateTime.year),
                        month: Int(dateTime.month),
                        day: Int(dateTime.day),
                        hour: dateTime.hour.value,
                        minute: dateTime.minute.value,
                        second: dateTime.second.value,
                        millisecond: dateTime.millisecond.value,
                        microsecond: dateTime.microsecond.value,
                        nanosecond: dateTime.nanosecond.value
                    )
                } catch { throw .invalidCalendar }
                let day: Calendar.Day
                do { day = try Calendar.Gregorian.day(of: dateTime.date) } catch { throw .unrepresentable }
                let seconds = Double(dateTime.hour.value * 3600 + dateTime.minute.value * 60 + dateTime.second.value)
                return .init(
                    _unchecked: Double(Int64(day)) + 1_721_424.5
                        + seconds / 86400 + Double(dateTime.totalNanoseconds) / 86_400_000_000_000
                )
            }

            @available(*, deprecated, message: "rewrite: .from($0)")
            public init(_ dateTime: Calendar.Gregorian.Moment) throws(Calendar.Gregorian.Julian.Error) {
                self = try .from(dateTime)
            }
        }

        extension Tagged where Tag == Calendar.Gregorian.Julian.Domain.Offset, Underlying == Double {
            public static var modified: Self { .init(_unchecked: 2_400_000.5) }
        }

        public func + (day: Calendar.Gregorian.Julian.Day, offset: Calendar.Gregorian.Julian.Offset) -> Calendar.Gregorian.Julian.Day {
            .init(_unchecked: day.underlying + offset.underlying)
        }
        public func - (day: Calendar.Gregorian.Julian.Day, offset: Calendar.Gregorian.Julian.Offset) -> Calendar.Gregorian.Julian.Day {
            .init(_unchecked: day.underlying - offset.underlying)
        }
        public func - (end: Calendar.Gregorian.Julian.Day, start: Calendar.Gregorian.Julian.Day) -> Calendar.Gregorian.Julian.Offset {
            .init(_unchecked: end.underlying - start.underlying)
        }

        extension Time.Instant {
            public init(_ day: Calendar.Gregorian.Julian.Day) throws(Calendar.Gregorian.Julian.Error) {
                guard day.underlying.isFinite else { throw .nonfinite }
                let seconds = (day.underlying - 2_440_587.5) * 86400
                guard seconds.isFinite, let whole = Int64(exactly: seconds.rounded(.down)) else {
                    throw .unrepresentable
                }
                let fraction = seconds - seconds.rounded(.down)
                let nanoseconds = Int32(min(max(fraction * 1_000_000_000, 0), 999_999_999))
                do { try self.init(secondsSinceUnixEpoch: whole, nanosecondFraction: nanoseconds) } catch { throw .unrepresentable }
            }
            public static func from(_ day: Calendar.Gregorian.Julian.Day) throws(Calendar.Gregorian.Julian.Error) -> Self {
                try Self(day)
            }
            public var julianDay: Calendar.Gregorian.Julian.Day { .from(self) }
        }

        extension Calendar.Moment where Date == Calendar.Gregorian.Date {
            public init(_ day: Calendar.Gregorian.Julian.Day) throws(Calendar.Gregorian.Julian.Error) {
                guard day.underlying.isFinite else { throw .nonfinite }
                let fixed = day.underlying - 1_721_424.5
                let floor = fixed.rounded(.down)
                guard let rawDay = Int64(exactly: floor) else { throw .unrepresentable }
                let date: Calendar.Gregorian.Date
                do { date = try Calendar.Gregorian.date(on: Calendar.Day(rawValue: rawDay)) } catch { throw .unrepresentable }
                let seconds = (fixed - floor) * 86400
                let whole = min(Int(seconds), 86399)
                let nanoseconds = Int(min(max((seconds - Double(whole)) * 1_000_000_000, 0), 999_999_999))
                do {
                    try self.init(
                        year: Int(date.year),
                        month: date.month,
                        day: Int(date.day),
                        hour: whole / 3600,
                        minute: (whole % 3600) / 60,
                        second: whole % 60,
                        millisecond: nanoseconds / 1_000_000,
                        microsecond: (nanoseconds % 1_000_000) / 1000,
                        nanosecond: nanoseconds % 1000
                    )
                } catch { throw .invalidCalendar }
            }
            public static func from(_ day: Calendar.Gregorian.Julian.Day) throws(Calendar.Gregorian.Julian.Error) -> Self { try Self(day) }
            public var julianDay: Calendar.Gregorian.Julian.Day {
                get throws(Calendar.Gregorian.Julian.Error) { try .from(self) }
            }
        }
    #endif
#endif
