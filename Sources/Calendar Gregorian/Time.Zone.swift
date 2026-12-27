#if Gregorian
    internal import Cardinal
    internal import Difference
    internal import Magnitude
    internal import Polarity
    internal import Tagged
    internal import Time

    extension Time.Zone {

        var duration: Swift::Duration {
            let offset = offset.underlying
            let magnitude = Int128(UInt(bitPattern: Int(bitPattern: offset.magnitude.value)))
            let seconds = offset.polarity == .negative ? -magnitude : magnitude
            return Swift::Duration(attoseconds: seconds * 1_000_000_000_000_000_000)
        }
    }
#endif
