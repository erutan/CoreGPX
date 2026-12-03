//
//  GPXExtensionsElement.swift
//  Pods
//
//  Created by Vincent on 14/7/19.
//

import Foundation

/// A duplicated class of `GPXRawElement`
///
/// This class is a public class as it is representative of all child extension tag types.
///
/// It is also inherits `GPXElement`, and therefore, works like any other 'native' element types.
open class GPXExtensionsElement: GPXElement, Codable {
    
    /// Tag name of extension element.
    public var name: String
    
    /// Text data content of the element.
    public var text: String?
    
    /// Attributes data of the element.
    public var attributes = [String : String]()
    
    /// Children tags of this element.
    public var children = [GPXExtensionsElement]()
    
    /// Easily get child tags via subscript.
    public subscript(name: String) -> GPXExtensionsElement {
        get {
            for child in children {
                if child.name == name {
                    return child
                }
            }
            return GPXExtensionsElement()
        }
    }
    
    /// For initializing with a raw element. Parser use only.
    ///
    /// - Parameters:
    ///     - raw: parser's raw element
    init(raw: GPXRawElement) {
        self.name = raw.name
        self.text = raw.text
        self.attributes = raw.attributes
        for child in raw.children {
            let tmp = GPXExtensionsElement(raw: child)
            self.children.append(tmp)
        }
    }
    
    /// Initialize with a tagName.
    public init(name: String) {
        self.name = name
        super.init()
    }
    
    /// Default initializer.
    required public init() {
        self.name = "Undefined"
    }
    
    // MARK:- GPX File Mutation
    
    override func tagName() -> String {
        return name
    }
    
    /// An element holding text and no elements is written on one line,
    /// `<name attributes>text</name>`; any other is an open tag, its
    /// children and a close tag. Text beside child elements is kept as CDATA.
    private var writesInline: Bool {
        children.isEmpty && !(text ?? "").isEmpty
    }

    private var attributeList: String? {
        guard !attributes.isEmpty else { return nil }
        return attributes
            .map { "\($0.key)=\"\($0.value.xmlAttributeEscaped)\"" }
            .joined(separator: " ")
    }

    override func addOpenTag(toGPX gpx: NSMutableString, indentationLevel: Int) {
        if writesInline {
            self.addProperty(forValue: text, gpx: gpx, tagName: tagName(), indentationLevel: indentationLevel, attribute: attributeList)
            return
        }
        let attribute = NSMutableString(string: attributeList.map { " " + $0 } ?? "")
        gpx.appendOpenTag(indentation: indent(forIndentationLevel: indentationLevel), tag: tagName(), attribute: attribute)
        if let text = text, !text.isEmpty {
            let cdata = text.replacingOccurrences(of: "]]>", with: "]]]]><![CDATA[>")
            gpx.append("\(indent(forIndentationLevel: indentationLevel + 1))<![CDATA[\(cdata)]]>\r\n")
        }
    }
    
    override func addChildTag(toGPX gpx: NSMutableString, indentationLevel: Int) {
        super.addChildTag(toGPX: gpx, indentationLevel: indentationLevel)
        
        for child in children {
            child.gpx(gpx, indentationLevel: indentationLevel)
        }
        
    }
    
    override func addCloseTag(toGPX gpx: NSMutableString, indentationLevel: Int) {
        if !writesInline {
            gpx.appendCloseTag(indentation: indent(forIndentationLevel: indentationLevel), tag: tagName())
        }
    }
 
}
