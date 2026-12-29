# calendar

Use the Calendar module when you have your own date representation and need to add days to it, count the days between two dates, or convert a date into another calendar's representation: describe the representation once as a Calendar<Date>, a pair of encode and decode directions between Date and the shared day coordinate Calendar.Day...

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/calendar", branch: "main")`
- `.product(name: "Calendar", package: "calendar")`
- `.product(name: "Calendar Gregorian", package: "calendar")`, which needs `traits: ["Gregorian"]` on the `.package` line
- `.product(name: "Calendar Dependency", package: "calendar")`, which needs `traits: ["Dependency"]` on the `.package` line

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Calendar` (library)
- `Calendar Gregorian` (library)
- `Calendar Dependency` (library)

## Traits

- `Gregorian`
- `Julian`
- `Dependency`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Calendar

- `Calendar` (enum)
- `Calendar.Day` (struct)
- `Calendar.Day.Error` (enum)
- `Calendar.Day.Offset` (typealias)
- `Calendar.Day.Time` (struct)
- `Calendar.Moment` (struct)
- `Calendar.System` (struct)
- `Calendar.System.Decode` (struct)
- `Calendar.System.Decode.Error` (enum)
- `Calendar.System.Encode` (struct)
- `Calendar.System.Encode.Error` (enum)
- `Calendar.System.Error` (enum)

### Calendar_Dependency

- `Calendar.System.Source` (struct)

### Calendar_Gregorian

- `Calendar.Gregorian` (enum)
- `Calendar.Gregorian.Conversion` (enum)
- `Calendar.Gregorian.Conversion.Error` (enum)
- `Calendar.Gregorian.Date` (struct)
- `Calendar.Gregorian.Day` (struct)
- `Calendar.Gregorian.Days` (enum)
- `Calendar.Gregorian.Easter` (enum)
- `Calendar.Gregorian.Easter.Error` (enum)
- `Calendar.Gregorian.Julian` (enum)
- `Calendar.Gregorian.Julian.Day` (typealias)
- `Calendar.Gregorian.Julian.Domain` (enum)
- `Calendar.Gregorian.Julian.Domain.Day` (enum)
- `Calendar.Gregorian.Julian.Domain.Offset` (enum)
- `Calendar.Gregorian.Julian.Error` (enum)
- `Calendar.Gregorian.Julian.Offset` (typealias)
- `Calendar.Gregorian.Moment` (typealias)
- `Calendar.Gregorian.Month` (struct)
- `Calendar.Gregorian.Month.Day` (struct)
- `Calendar.Gregorian.Month.Day.Error` (enum)
- `Calendar.Gregorian.Month.Error` (enum)
- `Calendar.Gregorian.Recurrence` (struct)
- `Calendar.Gregorian.Recurrence.Frequency` (enum)
- `Calendar.Gregorian.Unit` (enum)
- `Calendar.Gregorian.Week` (enum)
- `Calendar.Gregorian.Week.Day` (enum)
- `Calendar.Gregorian.Week.Day.Error` (enum)
- `Calendar.Gregorian.Year` (struct)
- `Calendar.Gregorian.Year.Month` (struct)
- `Calendar.Moment.Error` (enum)
