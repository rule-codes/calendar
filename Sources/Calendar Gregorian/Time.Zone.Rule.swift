#if Gregorian
    internal import Time

    extension Time.Zone.Rule {

        func first(at local: Time.Instant) throws(Time.Instant.Error) -> Time.Instant {
            let later = try instant(local: local, ambiguous: .earlier, skipped: .later)
            guard try later.advanced(exactly: offset(at: later).duration) != local else { return later }
            let earlier = try instant(local: local, ambiguous: .earlier, skipped: .earlier)
            return change(after: earlier, through: later)
        }

        func change(
            after start: Time.Instant,
            through end: Time.Instant
        ) -> Time.Instant {
            let zone = offset(at: start)
            var lower = start.seconds
            var upper = end.seconds
            while true {
                let middle = (lower & upper) &+ ((lower ^ upper) >> 1)
                guard middle > lower else { return Time.Instant(secondsSinceUnixEpoch: upper) }
                if offset(at: Time.Instant(secondsSinceUnixEpoch: middle)) == zone {
                    lower = middle
                } else {
                    upper = middle
                }
            }
        }
    }
#endif
