extension Calendar.System {
    public struct Decode {
        private let body: (DayNumber) throws(Calendar.System<Date>.Decode.Error) -> Date

        public init(_ body: @escaping (DayNumber) throws(Calendar.System<Date>.Decode.Error) -> Date) {
            self.body = body
        }
    }
}

extension Calendar.System.Decode {
    public func callAsFunction(_ day: DayNumber) throws(Error) -> Date {
        try body(day)
    }
}
