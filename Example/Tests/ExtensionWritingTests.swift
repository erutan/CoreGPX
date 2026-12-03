import XCTest
@testable import CoreGPX

/// Extension elements are written whole: attributes with text, attributes
/// alone, and elements that only hold other elements.
class ExtensionWritingTests: XCTestCase {

    private func reread(_ body: String) -> (xml: String, extensions: GPXExtensions?) {
        let root = GPXParser(withRawString: """
        <?xml version="1.0" encoding="UTF-8"?>
        <gpx version="1.1" creator="test" xmlns="http://www.topografix.com/GPX/1/1">
          <wpt lat="1" lon="2"><extensions>\(body)</extensions></wpt>
        </gpx>
        """)?.parsedData()
        let xml = root?.gpx() ?? ""
        return (xml, GPXParser(withRawString: xml)?.parsedData()?.waypoints.first?.extensions)
    }

    /// OsmAnd writes these. The text and the close tag used to be dropped,
    /// and the next element read back nested inside this one.
    func testAttributesWithText() {
        let (xml, extensions) = reread(#"<osmand:icon size="2">tent</osmand:icon><osmand:color>#f00</osmand:color>"#)
        XCTAssertTrue(XMLParser(data: Data(xml.utf8)).parse())
        XCTAssertEqual(extensions?.children.map(\.name), ["osmand:icon", "osmand:color"])
        XCTAssertEqual(extensions?["osmand:icon"].text, "tent")
        XCTAssertEqual(extensions?["osmand:icon"].attributes, ["size": "2"])
        XCTAssertEqual(extensions?["osmand:color"].text, "#f00")
    }

    func testAttributesAlone() {
        let extensions = reread(#"<note label="x"/>"#).extensions
        XCTAssertEqual(extensions?["note"].attributes, ["label": "x"])
        XCTAssertEqual(extensions?.children.count, 1)
    }

    /// A container's text reads as empty, and it used to be written with
    /// neither tag, hoisting its children a level.
    func testContainersKeepTheirChildren() {
        let extensions = reread("""
          <gpxx:WaypointExtension>
            <gpxx:DisplayMode>SymbolAndName</gpxx:DisplayMode>
          </gpxx:WaypointExtension>
        """).extensions
        XCTAssertEqual(extensions?.children.map(\.name), ["gpxx:WaypointExtension"])
        XCTAssertEqual(extensions?["gpxx:WaypointExtension"]["gpxx:DisplayMode"].text, "SymbolAndName")
    }
}
