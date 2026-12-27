#if Dependency
    public import Calendar
    public import Calendar_Gregorian
    public import Dependency

    extension Dependency.Values {

        public var calendar: Calendar.System<Calendar.Gregorian.Date>.Source {
            get { self[Calendar.Gregorian.Key.self] }
            set { self[Calendar.Gregorian.Key.self] = newValue }
        }
    }
#endif
