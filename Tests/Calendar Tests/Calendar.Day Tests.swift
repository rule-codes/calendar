import Calendar
import Testing

@Suite
struct `Calendar.Day Tests` {

    @Test
    func `days are ordered, subtract to their distance and add it back`() throws {
        let earlier = Calendar.Day(rawValue: -2)
        let later = Calendar.Day(rawValue: 5)
        let distance = later - earlier

        #expect(earlier < later)
        #expect(!(later < earlier))
        #expect(try earlier + distance == later)
    }
}
