import CiderKit
public import TypedHTML

/// What a `ConsolePage` holds: a `ConsoleContent`, or a `ConsoleCanvas` where the page lays out the whole window. Each
/// writes the page's one `<main>` and its one `<h1>`.
public protocol ConsolePageContent: FlowPart {
  /// The page's `<title>`.
  var pageTitle: Words { get }
}

public struct ConsolePage: Sendable {
  public let document: Document

  /// `overlays` stand outside the `<main>` a page's script may swap. `confirmDialog` writes the dialog every
  /// `ConsoleConfirm` opens and the tag that loads the kit's script that fills it (decision 135).
  public init(
    lang: LanguageTag, head: [any Metadata] = [],
    scheme: ConsoleScheme? = nil,
    content: any ConsolePageContent, overlays: [any Flow] = [],
    confirmDialog: ConsoleConfirmDialog? = nil, fileID: StaticString = #fileID,
    line: UInt = #line
  ) {
    let lang = lang.named("ConsolePage lang", at: CallSite(fileID: fileID, line: line))
    let kit: [any Metadata] = [
      Meta(
        name: "viewport", content: "width=device-width, initial-scale=1", fileID: fileID, line: line
      ),
      Link(href: URLValue(ConsoleStylesheet.path), rel: "stylesheet", fileID: fileID, line: line),
    ]
    let script: [any Metadata] =
      confirmDialog == nil
      ? []
      : [
        Script(
          src: URLValue(ConsoleConfirmScript.path), defer: true, fileID: fileID, line: line)
      ]
    document = Document(
      class: scheme.map { [$0.class] } ?? [], lang: lang,
      head: Head(
        title: content.pageTitle, children: kit + head + script, fileID: fileID, line: line),
      body: Body(
        class: [Kit.page], children: [content] + (confirmDialog?.markup ?? []) + overlays,
        fileID: fileID, line: line),
      fileID: fileID, line: line)
  }
}
