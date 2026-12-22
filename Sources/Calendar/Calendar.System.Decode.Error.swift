extension Calendar.System.Decode {
    public enum Error: Swift::Error, Swift::Equatable {
        case unsupported(Calendar.Day)
    }
}

extension Calendar.System.Decode.Error: Swift.Hashable where Date: Swift.Hashable {}
