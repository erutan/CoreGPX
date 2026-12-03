import XCTest
@testable import CoreGPX

/// A time is written with milliseconds when it has a fraction, and exactly
/// as before when it does not.
class FractionalSecondsWritingTests: XCTestCase {

    private let whole = Date(timeIntervalSince1970: 1_717_236_000) // 2024-06-01T10:00:00Z

    func testWholeSecondsAreWrittenAsBefore() {
        XCTAssertEqual(Convert.toString(from: whole), "2024-06-01T10:00:00Z")
    }

    func testFractionsAreWrittenAsMilliseconds() {
        XCTAssertEqual(Convert.toString(from: whole.addingTimeInterval(0.25)), "2024-06-01T10:00:00.250Z")
        XCTAssertEqual(Convert.toString(from: whole.addingTimeInterval(0.007)), "2024-06-01T10:00:00.007Z")
    }

    /// Rounded to the millisecond, carrying into the next second when needed.
    func testRoundingCarries() {
        XCTAssertEqual(Convert.toString(from: whole.addingTimeInterval(0.9996)), "2024-06-01T10:00:01Z")
        XCTAssertEqual(Convert.toString(from: whole.addingTimeInterval(0.0004)), "2024-06-01T10:00:00Z")
    }

    func testAWrittenFractionReadsBack() throws {
        let root = GPXRoot(creator: "test")
        let waypoint = GPXWaypoint(latitude: 1, longitude: 2)
        waypoint.time = whole.addingTimeInterval(0.25)
        root.add(waypoint: waypoint)
        let read = try XCTUnwrap(GPXParser(withRawString: root.gpx())?.parsedData()?.waypoints.first?.time)
        XCTAssertEqual(read.timeIntervalSince(whole), 0.25, accuracy: 1e-6)
    }
}
