extension Calendar.System {
    public enum Error: Swift::Error, Swift::Equatable {
        case encode(Encode.Error)
        case decode(Decode.Error)
        case arithmetic(Calendar.Day.Error)
    }
}

extension Calendar.System.Error: Swift.Hashable where Date: Swift.Hashable {}
