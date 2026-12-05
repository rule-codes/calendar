extension Swift.Int64 {
    /// The number of `day` on the count of days, day 1 being 0001-01-01 of the proleptic Gregorian calendar.
    public init(_ day: Calendar.Day) {
        self = day.rawValue
    }
}
