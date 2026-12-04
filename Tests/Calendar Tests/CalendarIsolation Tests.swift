import Calendar
import Difference
import Tagged
import Testing
import Time

private final class LocalDate {
    let value: Int64
    init(_ value: Int64) { self.value = value }
}

private final class LocalContext { var origin: Int64 = 10 }

private func makeCalendar() -> sending Calendar.System<LocalDate> {
    let context = LocalContext()
    return Calendar.System(
        day: { date throws(Calendar.System<LocalDate>.Encode.Error) in
            do throws(DayNumber.Error) {
                return try Calendar.Day(rawValue: date.value).adding(context.origin)
            } catch {
                throw .unsupported
            }
        },
        date: { day throws(Calendar.System<LocalDate>.Decode.Error) in
            do throws(Difference.Error) {
                return LocalDate(
                    Int64(
                        try Calendar.Day(rawValue: context.origin).distance(to: day).underlying
                            .intValue()
                    )
                )
            } catch {
                throw .unsupported(day)
            }
        }
    )
}

private actor CalendarReceiver {
    private var calendar: Calendar.System<LocalDate>?
}

extension CalendarReceiver {
    func store(_ calendar: sending Calendar.System<LocalDate>) { self.calendar = calendar }
    func day() throws(Calendar.System<LocalDate>.Encode.Error) -> Int64? {
        guard let calendar else { return nil }
        return Int64(try calendar.day(of: LocalDate(2)))
    }
}

private actor DateTimeReceiver {
    private var dateTime: Calendar.Moment<LocalDate>?
}

extension DateTimeReceiver {
    func store(_ dateTime: sending Calendar.Moment<LocalDate>) { self.dateTime = dateTime }
    func value() -> Int64? { dateTime?.date.value }
}

private func makeDateTime() -> sending Calendar.Moment<LocalDate> { Calendar.Moment(date: LocalDate(42)) }
private func requireSendable<T: Sendable>(_ value: T) {}
private struct EqualityOnly: Equatable { let value: Int }

enum `CalendarIsolation Tests` {}

extension `CalendarIsolation Tests` {
    @Suite struct `Calendars preserve isolation and ownership` {
        @Test func `local construction does not transfer aliases`() throws {
            let date = LocalDate(1)
            let calendar = makeCalendar()
            let value = Calendar.Moment(date: date)
            #expect(value.date === date)
            #expect(try calendar.day(of: date).rawValue == 11)
            #expect(try calendar.date(on: Calendar.Day(rawValue: 11)).value == date.value)
        }

        @Test func `equality does not require hashability`() {
            #expect(Calendar.Moment(date: EqualityOnly(value: 1)) == Calendar.Moment(date: EqualityOnly(value: 1)))
        }

        @Test func `conditional hashability and sendability remain available`() {
            let value = Calendar.Moment(date: Calendar.Day(rawValue: 42))
            requireSendable(value)
            #expect(Set([value, value]).count == 1)
        }

        @Test func `ordinary closures can retain locally aliased state`() throws {
            let context = LocalContext()
            let calendar = Calendar.System<LocalDate>(
                day: { date throws(Calendar.System<LocalDate>.Encode.Error) in
                    do throws(DayNumber.Error) {
                        return try Calendar.Day(rawValue: date.value).adding(context.origin)
                    } catch {
                        throw .unsupported
                    }
                },
                date: { day throws(Calendar.System<LocalDate>.Decode.Error) in
                    do throws(Difference.Error) {
                        return LocalDate(
                            Int64(
                                try Calendar.Day(rawValue: context.origin).distance(to: day).underlying
                                    .intValue()
                            )
                        )
                    } catch {
                        throw .unsupported(day)
                    }
                }
            )
            #expect(context.origin == 10)
            #expect(try calendar.day(of: LocalDate(1)).rawValue == 11)
        }

        @Test func `captured calendar state can be transferred as one region`() async throws {
            let receiver = CalendarReceiver()
            let calendar = makeCalendar()
            await receiver.store(calendar)
            #expect(try await receiver.day() == 12)
        }

        @Test func `non sendable date time can be transferred as one region`() async {
            let receiver = DateTimeReceiver()
            let value = makeDateTime()
            await receiver.store(value)
            #expect(await receiver.value() == 42)
        }
    }
}
