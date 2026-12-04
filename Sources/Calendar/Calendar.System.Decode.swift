extension Calendar.System {
    public struct Decode {
        private let body: (Calendar.Day) throws(Calendar.System<Date>.Decode.Error) -> Date

        public init(_ body: @escaping (Calendar.Day) throws(Calendar.System<Date>.Decode.Error) -> Date) {
            self.body = body
        }
    }
}

extension Calendar.System.Decode {
    public func callAsFunction(_ day: Calendar.Day) throws(Error) -> Date {
        try body(day)
    }
}
