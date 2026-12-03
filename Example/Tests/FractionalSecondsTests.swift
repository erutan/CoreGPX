import XCTest
@testable import CoreGPX

/// Fractional seconds in a timestamp are read, on the same fast path as
/// whole seconds.
class FractionalSecondsTests: XCTestCase {

    private func time(_ text: String) -> Date? {
        GPXParser(withRawString: """
        <?xml version="1.0" encoding="UTF-8"?>
        <gpx version="1.1" creator="test" xmlns="http://www.topografix.com/GPX/1/1">
          <wpt lat="1" lon="2"><time>\(text)</time></wpt>
        </gpx>
        """)?.parsedData()?.waypoints.first?.time
    }

    private let whole = Date(timeIntervalSince1970: 1_717_236_000) // 2024-06-01T10:00:00Z

    func testFractionsAreRead() throws {
        XCTAssertEqual(try XCTUnwrap(time("2024-06-01T10:00:00.250Z")).timeIntervalSince(whole), 0.25, accuracy: 1e-6)
        XCTAssertEqual(try XCTUnwrap(time("2024-06-01T10:00:00.5Z")).timeIntervalSince(whole), 0.5, accuracy: 1e-6)
        XCTAssertEqual(try XCTUnwrap(time("2024-06-01T10:00:00.123456Z")).timeIntervalSince(whole), 0.123456, accuracy: 1e-6)
    }

    func testWholeSecondsAreUnchanged() {
        XCTAssertEqual(time("2024-06-01T10:00:00Z"), whole)
    }

    func testTheFractionAloneIsReadByHand() {
        XCTAssertEqual(GPXDateParser.fractionalSeconds(in: "2024-06-01T10:00:00.007Z"), 0.007, accuracy: 1e-9)
        XCTAssertEqual(GPXDateParser.fractionalSeconds(in: "2024-06-01T10:00:00Z"), 0)
        XCTAssertEqual(GPXDateParser.fractionalSeconds(in: "2024-06-01T10:00:00.Z"), 0)
    }

    /// The maintainer's question on #108: no major cost on large files.
    func testParsingTenThousandFractionalPointsStaysFast() {
        var body = ""
        for i in 0..<10_000 {
            body += "<trkpt lat=\"1\" lon=\"2\"><time>2024-06-01T10:\(String(format: "%02d:%02d", (i / 60) % 60, i % 60)).\(String(format: "%03d", i % 1000))Z</time></trkpt>\n"
        }
        let xml = """
        <?xml version="1.0" encoding="UTF-8"?>
        <gpx version="1.1" creator="test" xmlns="http://www.topografix.com/GPX/1/1"><trk><trkseg>\(body)</trkseg></trk></gpx>
        """
        measure { _ = GPXParser(withRawString: xml)?.parsedData() }
    }
}
