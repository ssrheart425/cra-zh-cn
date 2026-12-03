import Foundation
import SwiftParser
import SwiftSyntax

// Parse Swift, never search-and-replace arbitrary bytes or executable binaries.
final class Extractor: SyntaxVisitor {
    let path: String
    let converter: SourceLocationConverter
    var rows: [[String: Any]] = []
    init(path: String, tree: SourceFileSyntax) {
        self.path = path
        converter = SourceLocationConverter(fileName: path, tree: tree)
        super.init(viewMode: .sourceAccurate)
    }
    override func visit(_ node: StringLiteralExprSyntax) -> SyntaxVisitorContinueKind {
        var template = ""
        var expressions: [String] = []
        var ranges: [[Int]] = []
        for segment in node.segments {
            if let s = segment.as(StringSegmentSyntax.self) { template += s.content.text }
            else if let e = segment.as(ExpressionSegmentSyntax.self) {
                template += "⟦\(expressions.count)⟧"
                expressions.append(e.description)
                ranges.append([e.position.utf8Offset, e.endPosition.utf8Offset])
            }
        }
        var parents: [String] = []
        var parent = node.parent
        for _ in 0..<5 {
            guard let p = parent else { break }
            parents.append(String(describing: p.syntaxNodeType) + ": " + String(p.trimmedDescription.prefix(180)))
            parent = p.parent
        }
        rows.append([
            "path": path, "start": node.positionAfterSkippingLeadingTrivia.utf8Offset,
            "end": node.endPositionBeforeTrailingTrivia.utf8Offset,
            "line": converter.location(for: node.positionAfterSkippingLeadingTrivia).line,
            "expressionRanges": ranges,
            "source": node.trimmedDescription, "text": template, "expressions": expressions,
            "opening": (node.openingPounds?.text ?? "") + node.openingQuote.text,
            "closing": node.closingQuote.text + (node.closingPounds?.text ?? ""),
            "context": parents
        ])
        return .visitChildren
    }
}
let root = URL(fileURLWithPath: CommandLine.arguments[1]).standardizedFileURL
var result: [[String: Any]] = []
for base in ["Sources/Cra", "Packages/CraCore/Sources/CraCore"] {
    let files = FileManager.default.enumerator(at: root.appendingPathComponent(base), includingPropertiesForKeys: nil)!
    for case let url as URL in files where url.pathExtension == "swift" {
        let text = try String(contentsOf: url, encoding: .utf8)
        let tree = Parser.parse(source: text)
        guard !tree.hasError else { fatalError("Invalid Swift: \(url.path)") }
        let path = String(url.path.dropFirst(root.path.count + 1))
        let visitor = Extractor(path: path, tree: tree)
        visitor.walk(tree)
        result += visitor.rows
    }
}
let data = try JSONSerialization.data(withJSONObject: result.sorted {
    ($0["path"] as! String, $0["start"] as! Int) < ($1["path"] as! String, $1["start"] as! Int)
}, options: [.sortedKeys])
FileHandle.standardOutput.write(data)
