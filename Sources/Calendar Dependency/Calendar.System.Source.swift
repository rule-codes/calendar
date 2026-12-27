#if Dependency
    public import Calendar

    extension Calendar.System {
        public struct Source: Sendable {
            private let body: @Sendable () -> sending Calendar.System<Date>

            public init(_ body: @escaping @Sendable () -> sending Calendar.System<Date>) {
                self.body = body
            }
        }
    }

    extension Calendar.System.Source {
        public func callAsFunction() -> sending Calendar.System<Date> { body() }
    }
#endif
