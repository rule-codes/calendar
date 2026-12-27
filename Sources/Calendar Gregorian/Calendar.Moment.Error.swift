#if Gregorian
    public import Calendar

    extension Calendar.Moment where Date == Calendar.Gregorian.Date {

        public enum Error {

            case yearOutOfRange(Int)

            case monthOutOfRange(Int)

            case dayOutOfRange(Int, month: Int, year: Int)

            case hourOutOfRange(Int)

            case minuteOutOfRange(Int)

            case secondOutOfRange(Int)

            case millisecondOutOfRange(Int)

            case microsecondOutOfRange(Int)

            case nanosecondOutOfRange(Int)
        }
    }

    extension Calendar.Moment.Error: Swift::Error {}
    extension Calendar.Moment.Error: Swift::Hashable {}
#endif
