import XCTest
@testable import CoreGPX

/// A parsed file's namespace declarations and schema location can be read and
/// given to a new root, so extensions written there stay declared.
class RootNamespaceTests: XCTestCase {

    private let garmin = """
    <?xml version="1.0" encoding="UTF-8"?>
    <gpx version="1.1" creator="test" xmlns="http://www.topografix.com/GPX/1/1"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xmlns:gpxx="http://www.garmin.com/xmlschemas/GpxExtensions/v3"
         xsi:schemaLocation="http://www.topografix.com/GPX/1/1 http://www.topografix.com/GPX/1/1/gpx.xsd http://www.garmin.com/xmlschemas/GpxExtensions/v3 http://www8.garmin.com/xmlschemas/GpxExtensionsv3.xsd">
      <wpt lat="1" lon="2"><extensions><gpxx:WaypointExtension/></extensions></wpt>
    </gpx>
    """

    func testParsedRootExposesItsNamespaces() {
        let root = GPXParser(withRawString: garmin)?.parsedData()
        XCTAssertEqual(root?.extensionAttributes?["xmlns:gpxx"], "http://www.garmin.com/xmlschemas/GpxExtensions/v3")
        XCTAssertTrue(root?.schemaLocation.contains("GpxExtensionsv3.xsd") == true)
    }

    /// Checked with a namespace-aware parser, which rejects undeclared prefixes.
    func testANewRootCarriesThemAndStaysNamespaceValid() {
        let source = GPXParser(withRawString: garmin)?.parsedData()
        let copy = GPXRoot(creator: "copy")
        copy.extensionAttributes = source?.extensionAttributes
        copy.schemaLocation = source?.schemaLocation ?? copy.schemaLocation
        copy.add(waypoints: source?.waypoints ?? [])

        let parser = XMLParser(data: Data(copy.gpx().utf8))
        parser.shouldProcessNamespaces = true
        XCTAssertTrue(parser.parse(), "\(String(describing: parser.parserError))")
        XCTAssertTrue(copy.gpx().contains("GpxExtensionsv3.xsd"))
    }
}
