#if Gregorian
    #if Julian
        internal import Cardinal
        public import Calendar
        public import Tagged
        public import Time

        extension Calendar.Gregorian {
            public enum Julian {}
        }

        extension Calendar.Gregorian.Julian {
            public typealias Day = Tagged<Domain.Day, Double>
            public typealias Offset = Tagged<Domain.Offset, Double>
        }

        extension Tagged where Tag == Calendar.Gregorian.Julian.Domain.Day, Underlying == Double {
            public static var unixEpoch: Self { .init(_unchecked: 2_440_587.5) }
            public static var j2000: Self { .init(_unchecked: 2_451_545.0) }
            public var modified: Double { underlying - 2_400_000.5 }

            public static func from(_ instant: Time.Instant) -> Self {
                .init(
                    _unchecked: 2_440_587.5 + Double(instant.seconds) / 86400
                        + Double(instant.nanoseconds) / 86_400_000_000_000
                )
            }

            public static func from(_ dateTime: Calendar.Gregorian.Moment) throws(Calendar.Gregorian.Julian.Error) -> Self {
                let day: Calendar.Day
                do { day = try Calendar.Gregorian.day(of: dateTime.date) } catch { throw .unrepresentable }
                let seconds = Double(
                    Int(bitPattern: Time.Conversion.seconds(hour: dateTime.hour, minute: dateTime.minute, second: dateTime.second))
                )
                return .init(
                    _unchecked: Double(Int64(day)) + 1_721_424.5
                        + seconds / 86400 + Double(dateTime.totalNanoseconds) / 86_400_000_000_000
                )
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
                let floor = seconds.rounded(.down)
                do {
                    guard let whole = Int64(exactly: floor),
                        let nanoseconds = Int32(exactly: min((seconds - floor) * 1_000_000_000, 999_999_999).rounded(.down))
                    else { throw Calendar.Gregorian.Julian.Error.unrepresentable }
                    try self.init(secondsSinceUnixEpoch: whole, nanosecondFraction: nanoseconds)
                } catch { throw .unrepresentable }
            }
        }

        extension Calendar.Moment where Date == Calendar.Gregorian.Date {
            public init(_ day: Calendar.Gregorian.Julian.Day) throws(Calendar.Gregorian.Julian.Error) {
                guard day.underlying.isFinite else { throw .nonfinite }
                let fixed = day.underlying - 1_721_424.5
                let floor = fixed.rounded(.down)
                let seconds = (fixed - floor) * 86400
                let wholeSeconds = min(seconds.rounded(.down), 86399)
                do {
                    guard let rawDay = Int64(exactly: floor),
                        let whole = Int64(exactly: wholeSeconds),
                        let nanoseconds = Int(exactly: min((seconds - wholeSeconds) * 1_000_000_000, 999_999_999).rounded(.down))
                    else { throw Calendar.Gregorian.Julian.Error.unrepresentable }
                    let clock = Time.Conversion.components(fromSeconds: whole)
                    self.init(
                        _unchecked: (),
                        date: try Calendar.Gregorian.date(on: Calendar.Day(rawValue: rawDay)),
                        hour: clock.hour,
                        minute: clock.minute,
                        second: clock.second,
                        nanoseconds: nanoseconds
                    )
                } catch { throw .unrepresentable }
            }
        }
    #endif
#endif
