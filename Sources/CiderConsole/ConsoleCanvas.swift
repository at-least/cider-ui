import CiderKit
public import TypedHTML

/// A page that lays out the whole window itself: a bar that stays at its top, and under it the page's `<main>`, which
/// has no width, room or gap of the kit's. A page of the console's column is a `ConsoleContent`.
public struct ConsoleCanvas: ConsolePageContent {
  public let content: [any Flow]
  public let pageTitle: Words

  /// `title:` is the page's `<h1>` and its `<title>`. The bar holds, in one row, `back:`, `tabs:`, the title and
  /// `actions:`; to 640px the title has a row under them.
  public init(
    back: ConsoleContent.Back? = nil, title: Words, tabs: ConsoleTabs? = nil,
    actions: [any Flow] = [], children: [any Flow] = [], fileID: StaticString = #fileID,
    line: UInt = #line
  ) {
    let site = CallSite(fileID: fileID, line: line)
    let title = title.named("ConsoleCanvas title", at: site)
    var bar: [any Flow] = []
    if let back { bar.append(back.link) }
    if let tabs { bar.append(tabs) }
    bar.append(
      H1(class: [ConsoleTypeStyle.h6Emph.class], children: [title], fileID: fileID, line: line))
    if !actions.isEmpty {
      bar.append(Div(class: [Kit.canvasActions], children: actions, fileID: fileID, line: line))
    }
    content = [
      Header(class: [Kit.canvasBar], children: bar, fileID: fileID, line: line),
      Main(id: MainLandmark.id, tabindex: -1, children: children, fileID: fileID, line: line),
      back?.refused ?? [],
    ]
    pageTitle = title
  }
}
