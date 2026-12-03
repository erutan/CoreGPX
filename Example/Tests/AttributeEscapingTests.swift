import XCTest
@testable import CoreGPX

/// Every string attribute is written escaped, so text holding `&`, `<`, `>`,
/// `"` or `'` gives a well-formed file that reads back as the same text.
class AttributeEscapingTests: XCTestCase {

    private let awkward = "Rock & Roll <\"quoted\"> it's"

    private func roundTrip(_ root: GPXRoot, file: StaticString = #filePath, line: UInt = #line) -> GPXRoot? {
        let xml = root.gpx()
        let parser = XMLParser(data: Data(xml.utf8))
        XCTAssertTrue(parser.parse(), "not well-formed: \(String(describing: parser.parserError))", file: file, line: line)
        return GPXParser(withRawString: xml)?.parsedData()
    }

    func testEmailAndCopyright() {
        let root = GPXRoot(creator: "test")
        let metadata = GPXMetadata()
        let author = GPXAuthor()
        let email = GPXEmail()
        email.emailID = awkward
        email.domain = awkward
        author.email = email
        metadata.author = author
        let copyright = GPXCopyright(author: awkward)
        metadata.copyright = copyright
        root.metadata = metadata

        let read = roundTrip(root)?.metadata
        XCTAssertEqual(read?.author?.email?.emailID, awkward)
        XCTAssertEqual(read?.author?.email?.domain, awkward)
        XCTAssertEqual(read?.copyright?.author, awkward)
    }

    func testExtensionAttribute() {
        let root = GPXRoot(creator: "test")
        let waypoint = GPXWaypoint(latitude: 1, longitude: 2)
        let extensions = GPXExtensions()
        let element = GPXExtensionsElement(name: "note")
        element.attributes = ["label": awkward]
        extensions.children = [element]
        waypoint.extensions = extensions
        root.add(waypoint: waypoint)

        XCTAssertEqual(roundTrip(root)?.waypoints.first?.extensions?["note"].attributes["label"], awkward)
    }

    func testCreatorAndRootAttributes() {
        let root = GPXRoot(withExtensionAttributes: ["xmlns:note": "urn:a&b"], schemaLocation: "urn:a&b note.xsd", creator: awkward)
        let xml = root.gpx()
        XCTAssertTrue(XMLParser(data: Data(xml.utf8)).parse())
        XCTAssertEqual(GPXParser(withRawString: xml)?.parsedData()?.creator, awkward)
    }

    func testLinkHref() {
        let root = GPXRoot(creator: "test")
        let waypoint = GPXWaypoint(latitude: 1, longitude: 2)
        waypoint.links = [GPXLink(withHref: "https://example.com/?a=1&b=2")]
        root.add(waypoint: waypoint)

        XCTAssertEqual(roundTrip(root)?.waypoints.first?.links.first?.href, "https://example.com/?a=1&b=2")
    }
}
