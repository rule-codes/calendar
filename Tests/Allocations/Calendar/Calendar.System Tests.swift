#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Calendar
    import Testing

    extension Allocations {
        // SAFETY: allocated once and never mutated after initialisation.
        nonisolated(unsafe) static let system = Calendar.System<Int>(day: { _ in Calendar.Day(rawValue: 0) }, date: { _ in 0 })

        @Test
        func `Calendar.System.correspondence keeps its two directions`() {
            Self.record("Calendar.System.correspondence", expected: 2) { Benchmark.consume(Self.system.correspondence) }
        }
    }
#endif
