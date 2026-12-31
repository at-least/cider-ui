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
    scriptData: [ScriptData] = [],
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
    scriptData: [ScriptData] = [],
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
    scriptData: [ScriptData], site: CallSite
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

  /// A page's `data-*` on the button, for the page's own script (decision 96). The button wears the console button's
  /// class, so console-button.css draws on it what it draws on a console button, and the names that sheet selects are
  /// refused: `data-size`, which the init called sets, `data-state`, which the page's script sets as it plays, and
  /// `data-variant` and `data-color`, which the play button is given no way to set, as it is always filled and never
  /// destructive.
  public struct ScriptData: Sendable {
    let attribute: DataAttribute?
    let refused: [KitRefusal]

    public init(
      name: StaticString, value: String, fileID: StaticString = #fileID, line: UInt = #line
    ) {
      var refused: [KitRefusal] = []
      attribute = CallSite(fileID: fileID, line: line).scriptData(
        name: name, value: value, typeName: "ConsolePlayButton.ScriptData",
        owner: "the play button",
        setters: Self.setters, refusing: &refused)
      self.refused = refused
    }

    /// The state the page's script writes as the button plays, for the example of it (decision 78): the public init
    /// refuses the name.
    package static let playing = ScriptData(attribute: DataAttribute(name: state, value: "playing"))

    /// The state the page's script writes on the button, and the value it has while it plays.
    private static let state: StaticString = "state"

    private init(attribute: DataAttribute?) {
      self.attribute = attribute
      self.refused = []
    }

    private static let setters = [
      ConsoleButton.OwnData.size.description:
        "which of its inits is called: the mark alone is large, the mark with words small",
      state.description: "the page's script, as it plays",
      ConsoleButton.OwnData.variant.description: "no parameter: a play button is always filled",
      ConsoleButton.OwnData.color.description: "no parameter: a play button is never destructive",
    ]
  }
}
