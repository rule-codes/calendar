#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Calendar
    import Testing

    extension Allocations {
        @Test
        func `Calendar.System.correspondence keeps its two directions`() {
            let system = Calendar.System<Int>(day: { _ in Calendar.Day(rawValue: 0) }, date: { _ in 0 })
            Self.record("Calendar.System.correspondence", expected: 2) { Benchmark.consume(system.correspondence) }
        }
    }
#endif
