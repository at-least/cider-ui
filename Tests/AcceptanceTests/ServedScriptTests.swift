import CiderConsole
import Foundation
import Testing

/// A script the kit ships, named as its file in dist/, which the browser tests load.
struct ShippedScript: CustomTestStringConvertible {
  let name: String
  let files:
    [(
      path: String,
      response: @Sendable (String?) -> (headers: [(name: String, value: String)], body: [UInt8])
    )]
  var testDescription: String { name }

  func response(_ acceptEncoding: String?) throws -> (headers: [String], body: [UInt8]) {
    let response = try #require(files.first).response(acceptEncoding)
    return (response.headers.map { "\($0.name): \($0.value)" }, response.body)
  }

  static let all = [
    ShippedScript(name: "console-confirm", files: ConsoleConfirmScript.servedFiles),
    ShippedScript(name: "console-player", files: ConsolePlayerScript.servedFiles),
  ]
}

/// Decisions 135 and 138: one file, named by its text's hash, as the stylesheets' are (decision 130).
@Test(arguments: ShippedScript.all)
func aScriptIsServedAloneAtAHashedPath(_ script: ShippedScript) throws {
  let paths = script.files.map(\.path)
  #expect(paths.count == 1)
  let path = try #require(paths.first)
  let (before, after) = ("/ciderui/\(script.name).", ".js")
  #expect(path.hasPrefix(before), "\(path)")
  #expect(path.hasSuffix(after), "\(path)")
  let hash = path.dropFirst(before.count).dropLast(after.count)
  #expect(hash.wholeMatch(of: #/[0-9a-f]{16}/#) != nil, "\(path)")
}

private let scriptHeaders = [
  "Content-Type: text/javascript; charset=utf-8",
  "Cache-Control: public, max-age=31536000, immutable", "Vary: Accept-Encoding",
]

/// Decisions 135 and 138: the plain body is the file the browser test loads.
@Test(arguments: ShippedScript.all, [nil, "br", "gzip;q=0"])
func aRequestThatTakesNoGzipIsSentTheScriptPlain(
  _ script: ShippedScript, _ acceptEncoding: String?
) throws {
  let response = try script.response(acceptEncoding)
  #expect(response.headers == scriptHeaders)
  let dist = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
    .appending(path: "../../dist/\(script.name).js").standardized
  let isDist = try Data(response.body) == Data(contentsOf: dist)
  #expect(isDist, "the plain body is not dist/\(script.name).js")
}

/// Decisions 135 and 138.
@Test(arguments: ShippedScript.all, ["gzip", "br, gzip", "*"])
func aRequestThatTakesGzipIsSentTheScriptGzipped(_ script: ShippedScript, _ acceptEncoding: String)
  throws
{
  let response = try script.response(acceptEncoding)
  #expect(response.headers == scriptHeaders + ["Content-Encoding: gzip"])
  let plain = try script.response(nil).body
  #expect(try gunzipped(response.body) == plain)
}
