import XCTest
@testable import CoreGPX

/// `<ageofdgpsdata>` and `<dgpsid>` read back as written, in GPX 1.1 and 1.0.
class DGPSFieldTests: XCTestCase {

    func testReadsAgeOfDGPSDataInBothVersions() {
        for version in ["1.1", "1.0"] {
            let namespace = "http://www.topografix.com/GPX/" + version.replacingOccurrences(of: ".", with: "/")
            let waypoint = GPXParser(withRawString: """
            <?xml version="1.0" encoding="UTF-8"?>
            <gpx version="\(version)" creator="test" xmlns="\(namespace)">
              <wpt lat="1" lon="2"><ageofdgpsdata>3.5</ageofdgpsdata><dgpsid>12</dgpsid></wpt>
            </gpx>
            """)?.parsedData()?.waypoints.first
            XCTAssertEqual(waypoint?.ageofDGPSData, 3.5, "GPX \(version)")
            XCTAssertEqual(waypoint?.DGPSid, 12, "GPX \(version)")
        }
    }

    func testWrittenValueReadsBack() {
        let root = GPXRoot(creator: "test")
        let waypoint = GPXWaypoint(latitude: 1, longitude: 2)
        waypoint.ageofDGPSData = 3.5
        waypoint.DGPSid = 12
        root.add(waypoint: waypoint)
        let read = GPXParser(withRawString: root.gpx())?.parsedData()?.waypoints.first
        XCTAssertEqual(read?.ageofDGPSData, 3.5)
        XCTAssertEqual(read?.DGPSid, 12)
    }
}
