#if Gregorian
    public import Calendar
    extension Calendar.Gregorian.Easter {

        public enum Error {

            case yearOutOfRange(Int)
        }
    }

    extension Calendar.Gregorian.Easter.Error: Swift::Error {}
    extension Calendar.Gregorian.Easter.Error: Swift::Hashable {}
#endif
