extension Calendar.System {
    public struct Encode {
        private let body: (Date) throws(Calendar.System<Date>.Encode.Error) -> Calendar.Day

        public init(_ body: @escaping (Date) throws(Calendar.System<Date>.Encode.Error) -> Calendar.Day) {
            self.body = body
        }
    }
}

extension Calendar.System.Encode {
    public func callAsFunction(_ date: Date) throws(Error) -> Calendar.Day {
        try body(date)
    }
}
