#if Gregorian
    internal import Cardinal
    internal import Magnitude
    internal import Polarity
    internal import Tagged
    internal import Time

    extension Time.Zone.Rule {

        func first(at local: Time.Instant) throws(Time.Instant.Error) -> Time.Instant {
            let later = try instant(local: local, ambiguous: .earlier, skipped: .later)
            guard try later.advanced(exactly: .seconds(seconds(at: later))) != local else { return later }
            let earlier = try instant(local: local, ambiguous: .earlier, skipped: .earlier)
            return try change(after: earlier, through: later)
        }

        func change(
            after start: Time.Instant,
            through end: Time.Instant
        ) throws(Time.Instant.Error) -> Time.Instant {
            let zone = offset(at: start)
            var lower = start.seconds
            var upper = end.seconds
            while upper - lower > 1 {
                let middle = lower + (upper - lower) / 2
                if offset(at: try Time.Instant(secondsSinceUnixEpoch: middle, nanosecondFraction: 0)) == zone {
                    lower = middle
                } else {
                    upper = middle
                }
            }
            return try Time.Instant(secondsSinceUnixEpoch: upper, nanosecondFraction: 0)
        }

        func seconds(at instant: Time.Instant) -> Int64 {
            let offset = offset(at: instant).offset.underlying
            let magnitude = Int64(Int(bitPattern: offset.magnitude.value))
            return offset.polarity == .negative ? -magnitude : magnitude
        }
    }
#endif
