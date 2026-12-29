/// Decision 138: the console player's script, which `swift run examples` writes to `distPath` from `ConsolePlayer`, served
/// as the confirm dialog's is (decision 135).
enum PlayerScript {
  static let distPath = "dist/console-player.js"
  static let generatedPath = "Sources/CiderConsole/ConsolePlayerScript.generated.swift"

  static func source(js: String) -> String {
    servedTextSource(
      type: "ConsolePlayerScript", from: distPath,
      doc:
        "Decision 138: `ConsolePlayer` writes the tag that loads `path`, and a site's route sends each of `servedFiles`.",
      path: "static let path = \"/ciderui/console-player.\(fnv1a(js)).js\"",
      contentType: "text/javascript; charset=utf-8", text: js)
      + "  static let plain = Array(ConsolePlayer.script.utf8)\n}\n"
  }
}
