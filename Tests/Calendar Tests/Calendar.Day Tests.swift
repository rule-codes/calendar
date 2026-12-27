import Calendar
import Cardinal
import Difference
import Magnitude
import Polarity
import Tagged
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

    @Test
    func `the distance of two days agrees with wider arithmetic`() throws {
        let values: [Int64] = [.min, .min + 1, -4_611_686_018_427_387_905, -719_163, -1, 0, 1, 146_097, 6_148_914_691_236_517_205, .max - 1, .max]
        for start in values {
            for end in values {
                let distance = Calendar.Day(rawValue: start).distance(to: Calendar.Day(rawValue: end))
                let exact = Int128(end) - Int128(start)
                #expect(UInt(distance.underlying.magnitude.value) == UInt(exact.magnitude))
                #expect((distance.underlying.polarity == .negative) == (exact < 0))
                #expect(try Calendar.Day(rawValue: start) + distance == Calendar.Day(rawValue: end))
            }
        }
    }
}
