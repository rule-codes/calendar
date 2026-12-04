#if Gregorian
    public import Calendar
    public import Time

    extension Time.Epoch where Reference == Calendar.Gregorian.Moment {

        public static var unix: Self {
            Self(
                referenceDate: .init(
                    _unchecked: (),
                    year: 1970,
                    month: 1,
                    day: 1,
                    hour: 0,
                    minute: 0,
                    second: 0
                )
            )
        }

        public static var ntp: Self {
            Self(
                referenceDate: .init(
                    _unchecked: (),
                    year: 1900,
                    month: 1,
                    day: 1,
                    hour: 0,
                    minute: 0,
                    second: 0
                )
            )
        }

        public static var gps: Self {
            Self(
                referenceDate: .init(
                    _unchecked: (),
                    year: 1980,
                    month: 1,
                    day: 6,
                    hour: 0,
                    minute: 0,
                    second: 0
                )
            )
        }

        public static var tai: Self {
            Self(
                referenceDate: .init(
                    _unchecked: (),
                    year: 1958,
                    month: 1,
                    day: 1,
                    hour: 0,
                    minute: 0,
                    second: 0
                )
            )
        }

        public static var windows: Self {
            Self(
                referenceDate: .init(
                    _unchecked: (),
                    year: 1601,
                    month: 1,
                    day: 1,
                    hour: 0,
                    minute: 0,
                    second: 0
                )
            )
        }

        public static var appleAbsolute: Self {
            Self(
                referenceDate: .init(
                    _unchecked: (),
                    year: 2001,
                    month: 1,
                    day: 1,
                    hour: 0,
                    minute: 0,
                    second: 0
                )
            )
        }

        @available(*, deprecated, renamed: "windows")
        public static var windowsFileTime: Self { windows }

        @available(*, deprecated, renamed: "Calendar.Gregorian.Conversion")
        public typealias Conversion = Calendar.Gregorian.Conversion
    }
#endif
