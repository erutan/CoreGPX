import XCTest
@testable import CoreGPX

/// Element text is read whole: entities keep the spaces around them, and an
/// element that only holds other elements has no text.
class TextParsingTests: XCTestCase {

    private func parse(_ body: String) -> GPXRoot? {
        GPXParser(withRawString: """
        <?xml version="1.0" encoding="UTF-8"?>
        <gpx version="1.1" creator="test" xmlns="http://www.topografix.com/GPX/1/1">
        \(body)
        </gpx>
        """)?.parsedData()
    }

    func testSpacesAroundEntitiesSurvive() {
        let waypoint = parse("""
          <wpt lat="1" lon="2">
            <name>Camp &amp; Lake</name>
            <desc>a &lt; b &gt; c</desc>
            <cmt>  padded  </cmt>
          </wpt>
        """)?.waypoints.first
        XCTAssertEqual(waypoint?.name, "Camp & Lake")
        XCTAssertEqual(waypoint?.desc, "a < b > c")
        XCTAssertEqual(waypoint?.comment, "padded")
    }

    /// CoreGPX writes such names as CDATA; they read back the same.
    func testWrittenTextReadsBackTheSame() {
        let root = GPXRoot(creator: "test")
        let waypoint = GPXWaypoint(latitude: 1, longitude: 2)
        waypoint.name = "Ruins & Rock Art"
        root.add(waypoint: waypoint)
        XCTAssertEqual(GPXParser(withRawString: root.gpx())?.parsedData()?.waypoints.first?.name, "Ruins & Rock Art")
    }

    /// The indentation inside a container used to read as empty text, and the
    /// writer then dropped the container's tags, hoisting its children.
    func testNestedExtensionsSurviveAWrite() {
        let root = parse("""
          <wpt lat="1" lon="2"><extensions>
            <gpxx:WaypointExtension>
              <gpxx:DisplayMode>SymbolAndName</gpxx:DisplayMode>
            </gpxx:WaypointExtension>
          </extensions></wpt>
        """)
        let container = root?.waypoints.first?.extensions?["gpxx:WaypointExtension"]
        XCTAssertNil(container?.text)

        let reread = GPXParser(withRawString: root?.gpx() ?? "")?.parsedData()
        XCTAssertEqual(reread?.waypoints.first?.extensions?["gpxx:WaypointExtension"]["gpxx:DisplayMode"].text, "SymbolAndName")
    }
}
