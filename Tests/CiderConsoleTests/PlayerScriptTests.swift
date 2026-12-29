import Foundation
import Repository
import Testing
import TypedHTML

@testable import CiderConsole
@testable import examples
@testable import generate

/// Decision 138: the script's one source is `ConsolePlayer.script`, its names read from `Kit`.
@Test func thePlayerScriptFileIsWhatExamplesWritesNow() throws {
  #expect(playerScript.path == PlayerScript.distPath)
  let isFresh = try repositoryFile(PlayerScript.distPath) == ConsolePlayer.script
  #expect(isFresh, "\(PlayerScript.distPath) is not ConsolePlayer.script: run npm run generate")
}

/// Decision 138: the script finds what the player writes by the names the player writes them with.
@Test func thePlayerScriptReadsEachNameThePlayerWrites() {
  let html = ConsolePlayer(
    id: "film", title: "The boat", src: "/boat.mp4",
    labels: ConsolePlayer.Labels(
      play: "Play", pause: "Pause", scrubber: "Position", fullScreen: "Full screen",
      exitFullScreen: "Exit full screen"),
    captions: ConsolePlayer.Captions(
      ariaLabel: "Captions", off: "Off",
      track: ConsolePlayer.Track(label: "English", srclang: "en", src: "/en.vtt"))
  ).markup.map { $0.render().html }.joined()
  let script = ConsolePlayer.script
  for name in [
    Kit.player, Kit.playerVideo, Kit.playerOverlay, Kit.playerPlay, Kit.playerCue,
    Kit.playerScrubber,
  ].map(\.name) {
    #expect(script.contains("\".\(name)\""), "the script reads no .\(name)")
    let found = html.components(separatedBy: "class=\"\(name)\"").count - 1
    #expect(found == 1, "wanted once in the player: \(name), found \(found) in \(html)")
  }
  for part in [ConsolePlayer.fullScreen, ConsolePlayer.elapsed, ConsolePlayer.remaining] {
    #expect(script.contains("[data-\(ConsolePlayer.part)=\(part)]"))
    #expect(html.contains("data-\(ConsolePlayer.part)=\"\(part)\""), "got: \(html)")
  }
  #expect(script.contains("[data-\(ConsolePlayer.track)]"))
  #expect(html.contains("data-\(ConsolePlayer.track)=\"0\""), "got: \(html)")
  #expect(!script.contains("getElementById"), "an id is the page's too, made at run time")
}
