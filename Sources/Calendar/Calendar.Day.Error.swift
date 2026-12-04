extension Calendar.Day {
    public enum Error {
        case overflow
    }
}

extension Calendar.Day.Error: Swift::Equatable {}

extension Calendar.Day.Error: Swift::Error {}
