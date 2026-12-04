extension Calendar.System {
    public struct Encode {
        private let body: (Date) throws(Calendar.System<Date>.Encode.Error) -> DayNumber

        public init(_ body: @escaping (Date) throws(Calendar.System<Date>.Encode.Error) -> DayNumber) {
            self.body = body
        }
    }
}

extension Calendar.System.Encode {
    public func callAsFunction(_ date: Date) throws(Error) -> DayNumber {
        try body(date)
    }
}
