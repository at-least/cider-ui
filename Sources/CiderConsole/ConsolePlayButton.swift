import CiderIcons
import CiderKit
public import TypedHTML

/// A button that plays a sound or a clip in place, at rest until the page's script says otherwise: the kit ships none for
/// it. On the button, the script sets `data-state="playing"` while it plays, which draws the stop mark in its ring, and
/// the property `--cui-console-play-button-progress` to how far it is, `40%`. On a button of an `ariaLabel` alone it sets
/// the `aria-label` to what a press then does; one of words writes both.
public struct ConsolePlayButton: PhrasingPart {
  public let content: [any Phrasing]

  /// The mark alone, on the button's largest size: what a page is about to play.
  public init(
    ariaLabel: Words, id: ID? = nil, class: [Class] = [],
    scriptData: [ConsoleButton.ScriptData] = [],
    fileID: StaticString = #fileID, line: UInt = #line
  ) {
    let site = CallSite(fileID: fileID, line: line)
    content = Self.content(
      aria: ARIA(
        label: ariaLabel.named("ConsolePlayButton ariaLabel", at: site), fileID: fileID, line: line),
      words: [], size: .large, id: id,
      classes: [Kit.buttonIcon] + `class`.map { $0.named("ConsolePlayButton class", at: site) },
      scriptData: scriptData,
      site: site)
  }

  /// The mark and the word for a press, on the button's smallest size, as a row of a table has it: `paused` at rest,
  /// `playing` while it plays.
  public init(
    paused: Words, playing: Words, id: ID? = nil, class: [Class] = [],
    scriptData: [ConsoleButton.ScriptData] = [],
    fileID: StaticString = #fileID, line: UInt = #line
  ) {
    let site = CallSite(fileID: fileID, line: line)
    content = Self.content(
      aria: nil,
      words: [
        Span(
          class: [Kit.playButtonPaused],
          children: [paused.named("ConsolePlayButton paused", at: site)], fileID: fileID, line: line
        ),
        Span(
          class: [Kit.playButtonPlaying],
          children: [playing.named("ConsolePlayButton playing", at: site)], fileID: fileID,
          line: line),
      ],
      size: .small, id: id,
      classes: `class`.map { $0.named("ConsolePlayButton class", at: site) },
      scriptData: scriptData, site: site)
  }

  private static func content(
    aria: ARIA?, words: [any Phrasing], size: ConsoleButton.Size, id: ID?, classes: [Class],
    scriptData: [ConsoleButton.ScriptData], site: CallSite
  ) -> [any Phrasing] {
    let (fileID, line) = (site.fileID, site.line)
    let glyph = Span(
      class: [Kit.playButtonGlyph], aria: ARIA(hidden: true, fileID: fileID, line: line),
      children: [
        Lucide.play(class: [Kit.playButtonPaused], fileID: fileID, line: line),
        Lucide.square(class: [Kit.playButtonPlaying], fileID: fileID, line: line),
      ], fileID: fileID, line: line)
    return [
      Button(
        type: .button, id: id?.named("ConsolePlayButton id", at: site),
        class: [Kit.button, Kit.playButton] + classes,
        aria: aria,
        dataset: [
          DataAttribute(
            name: ConsoleButton.OwnData.size, value: size.value, fileID: fileID, line: line)
        ] + scriptData.compactMap(\.attribute),
        children: [glyph] + words, fileID: fileID, line: line),
      scriptData.flatMap(\.refused),
    ]
  }
}
