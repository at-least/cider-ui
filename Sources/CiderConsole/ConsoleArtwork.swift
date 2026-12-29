import CiderKit
public import TypedHTML

/// A 16:9 picture that fills the width it is given, and the same box with a line of words where there is no picture yet.
public struct ConsoleArtwork: PhrasingPart {
  public let content: [any Phrasing]

  /// The picture; `loading: .lazy` is for one below the window's first screen.
  public init(
    src: URLValue, alt: Alt, loading: Loading? = nil, id: ID? = nil, class: [Class] = [],
    fileID: StaticString = #fileID, line: UInt = #line
  ) {
    let site = CallSite(fileID: fileID, line: line)
    content = [
      Img(
        alt: alt.named("ConsoleArtwork alt", at: site),
        src: src.named("ConsoleArtwork src", at: site), loading: loading,
        id: id?.named("ConsoleArtwork id", at: site),
        class: [Kit.artwork] + `class`.map { $0.named("ConsoleArtwork class", at: site) },
        fileID: fileID, line: line)
    ]
  }

  /// The box of a picture that is not there, which says so.
  public init(
    placeholder: Words, id: ID? = nil, class: [Class] = [],
    fileID: StaticString = #fileID, line: UInt = #line
  ) {
    let site = CallSite(fileID: fileID, line: line)
    content = [
      Span(
        id: id?.named("ConsoleArtwork id", at: site),
        class: [Kit.artwork] + `class`.map { $0.named("ConsoleArtwork class", at: site) },
        children: [placeholder.named("ConsoleArtwork placeholder", at: site)],
        fileID: fileID, line: line)
    ]
  }
}
