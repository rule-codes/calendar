internal import Cardinal
public import Coordinate
public import Difference
internal import Magnitude
internal import Polarity
public import Tagged

extension Calendar {
    public struct Day {
        private let position: Coordinate<1, Int64>

        public init(rawValue: Int64) { position = Coordinate(rawValue: rawValue) }
    }
}

extension Calendar.Day {
    public typealias Offset = Tagged<Calendar.Day, Difference>
    public var rawValue: Int64 { position[0] }

    private static func displacement(from start: Self, to end: Self) -> Offset {
        let isBackward = end.rawValue < start.rawValue
        let distance = isBackward ? start.rawValue &- end.rawValue : end.rawValue &- start.rawValue
        return Offset(
            _unchecked: Difference(
                polarity: isBackward ? .negative : .positive,
                magnitude: Difference.Magnitude(Cardinal(UInt(UInt64(bitPattern: distance))))
            )
        )
    }

    public func advanced(by offset: Offset) throws(Error) -> Self {
        let value = offset.underlying
        let magnitude = Int128(UInt(bitPattern: Int(bitPattern: value.magnitude.value)))
        let delta = value.polarity == .negative ? -magnitude : magnitude
        guard let result = Int64(exactly: Int128(rawValue) + delta) else { throw .overflow }
        return Self(rawValue: result)
    }

    public func adding(_ days: Int64) throws(Error) -> Self {
        try advanced(by: Offset(exactly: Int(days)))
    }

    public func distance(to other: Self) -> Offset { Self.displacement(from: self, to: other) }
    public static func < (lhs: Self, rhs: Self) -> Bool { lhs.rawValue < rhs.rawValue }
    public static func + (lhs: Self, rhs: Offset) throws(Error) -> Self {
        try lhs.advanced(by: rhs)
    }
    public static func - (lhs: Self, rhs: Self) -> Offset { rhs.distance(to: lhs) }
}

extension Calendar.Day: Swift::Sendable {}
extension Calendar.Day: Swift::Hashable {}

extension Calendar.Day: Swift::Comparable {}

extension Calendar.Day: Swift::RawRepresentable {}
