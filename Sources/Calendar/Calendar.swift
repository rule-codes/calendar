internal import Difference
internal import Either
public import Optic

public enum Calendar {}

extension Calendar {
    public struct System<Date> {
        public let correspondence:
            Optic<Date, Date, DayNumber, DayNumber>
                .Isomorphism.Partial<Calendar.System<Date>.Encode.Error, Calendar.System<Date>.Decode.Error>

        public init(
            encode: Calendar.System<Date>.Encode,
            decode: Calendar.System<Date>.Decode
        ) {
            self.correspondence = .init(
                forward: { date throws(Calendar.System<Date>.Encode.Error) in try encode(date) },
                backward: { day throws(Calendar.System<Date>.Decode.Error) in try decode(day) }
            )
        }
    }
}

extension Calendar.System {
    public var encode: Encode { .init(correspondence.forward) }

    public var decode: Decode { .init(correspondence.backward) }

    public init(
        dayNumber: @escaping (Date) throws(Calendar.System<Date>.Encode.Error) -> DayNumber,
        date: @escaping (DayNumber) throws(Calendar.System<Date>.Decode.Error) -> Date
    ) {
        self.init(encode: .init(dayNumber), decode: .init(date))
    }

    public func dayNumber(of date: Date) throws(Calendar.System<Date>.Encode.Error) -> DayNumber {
        try correspondence.forward(date)
    }

    public func date(on day: DayNumber) throws(Calendar.System<Date>.Decode.Error) -> Date {
        try correspondence.backward(day)
    }
}

extension Calendar.System {
    @_disfavoredOverload
    public func adding(days: Int64, to date: Date) throws(Calendar.System<Date>.Error) -> Date {
        try adding(days: DayNumber.Offset(exactly: Int(days)), to: date)
    }

    public func adding(days: DayNumber.Offset, to date: Date) throws(Calendar.System<Date>.Error) -> Date {
        let day: DayNumber
        do throws(Calendar.System<Date>.Encode.Error) {
            day = try dayNumber(of: date)
        } catch {
            throw .encode(error)
        }
        let result: DayNumber
        do throws(DayNumber.Error) {
            result = try day.advanced(by: days)
        } catch {
            throw .arithmetic(error)
        }
        do throws(Calendar.System<Date>.Decode.Error) {
            return try self.date(on: result)
        } catch {
            throw .decode(error)
        }
    }

    public func distance(
        from start: Date,
        to end: Date
    ) throws(Calendar.System<Date>.Error) -> DayNumber.Offset {
        let first: DayNumber
        let last: DayNumber
        do throws(Calendar.System<Date>.Encode.Error) {
            first = try dayNumber(of: start)
            last = try dayNumber(of: end)
        } catch {
            throw .encode(error)
        }
        return first.distance(to: last)
    }
}

extension Calendar.System {
    public func convert<OtherDate>(
        _ date: Date,
        to calendar: Calendar.System<OtherDate>
    ) throws(Calendar.System<Date>.Error) -> OtherDate {
        let conversion = correspondence.appending(calendar.correspondence.reversed)
        do throws(Either<Calendar.System<Date>.Encode.Error, Calendar.System<OtherDate>.Decode.Error>) {
            return try conversion.forward(date)
        } catch {
            switch error {
            case .left(let error): throw .encode(error)
            case .right(.unsupported(let day)): throw .decode(.unsupported(day))
            }
        }
    }
}
