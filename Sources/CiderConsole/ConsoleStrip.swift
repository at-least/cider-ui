import CiderKit
public import TypedHTML

/// A row of 16:9 pictures, scrolled sideways, each a link: a film's shots, a set of files.
public struct ConsoleStrip: FlowPart {
  public let content: [any Flow]

  /// `current:` is the `href` of the cell whose content the page shows. Without a `size:` a picture is 150px wide, eight
  /// of them across a window of 1440px.
  public init(
    ariaLabel: Words, group: Group, otherGroups: [Group] = [], current: URLValue? = nil,
    size: Size? = nil, id: ID? = nil, class: [Class] = [],
    fileID: StaticString = #fileID, line: UInt = #line
  ) {
    let site = CallSite(fileID: fileID, line: line)
    let groups = [group] + otherGroups
    let cells = groups.flatMap(\.cells)
    var refused = cells.flatMap(\.refused)
    site.refuseRepeated(cells.map(\.href), part: "ConsoleStrip", items: "cells", into: &refused)
    content = [
      Nav(
        id: id?.named("ConsoleStrip id", at: site),
        class: [Kit.strip] + `class`.map { $0.named("ConsoleStrip class", at: site) },
        aria: ARIA(
          label: ariaLabel.named("ConsoleStrip ariaLabel", at: site), fileID: fileID, line: line),
        dataset: size.map {
          [DataAttribute(name: "size", value: $0.value, fileID: fileID, line: line)]
        } ?? [],
        children: groups.map { $0.markup(current: current) }, fileID: fileID, line: line),
      refused,
    ]
  }

  public struct Group: Sendable {
    let title: Words?
    let cells: [Cell]
    let site: CallSite

    /// `title:` stays in view for as long as one of its cells does.
    public init(
      title: Words? = nil, cell: Cell, otherCells: [Cell] = [], fileID: StaticString = #fileID,
      line: UInt = #line
    ) {
      let site = CallSite(fileID: fileID, line: line)
      self.title = title?.named("ConsoleStrip.Group title", at: site)
      self.cells = [cell] + otherCells
      self.site = site
    }

    fileprivate func markup(current: URLValue?) -> Div {
      let (fileID, line) = (site.fileID, site.line)
      let header: [any Flow] =
        title.map {
          [
            P(
              class: [Kit.stripHeader], children: site.optionalSpan(Kit.stripTitle, words: $0),
              fileID: fileID, line: line)
          ]
        } ?? []
      return Div(
        class: [Kit.stripGroup], children: header + cells.map { $0.markup(current: current) },
        fileID: fileID, line: line)
    }
  }

  public struct Cell: Sendable {
    let label: Words
    /// Decision 131: nil where refused, and the cell links nowhere.
    let href: URLValue?
    let picture: Picture?
    let detail: Words?
    let tip: Words?
    let mark: Mark?
    let unused: Bool
    let site: CallSite
    let refused: [KitRefusal]

    /// Without a `picture:` the cell is an empty box, for one not made yet. `detail:` is a second line under the label,
    /// `tip:` a line over the cell while the pointer or the keyboard is on it, in a browser that places it (Chrome's
    /// anchor positioning). `unused:` dims the picture alone: a word of the cell says why.
    public init(
      label: Words, href: URLValue, picture: Picture? = nil, detail: Words? = nil,
      tip: Words? = nil, mark: Mark? = nil, unused: Bool = false,
      fileID: StaticString = #fileID, line: UInt = #line
    ) {
      let site = CallSite(fileID: fileID, line: line)
      var refused: [KitRefusal] = []
      self.label = label.named("ConsoleStrip.Cell label", at: site)
      self.href = site.linkTarget(href, named: "ConsoleStrip.Cell href", refusing: &refused)
      self.picture = picture
      self.detail = detail?.named("ConsoleStrip.Cell detail", at: site)
      self.tip = tip?.named("ConsoleStrip.Cell tip", at: site)
      self.mark = mark
      self.unused = unused
      self.site = site
      self.refused = refused
    }

    fileprivate func markup(current: URLValue?) -> A {
      let (fileID, line) = (site.fileID, site.line)
      let drawn: any Phrasing =
        picture?.markup
        ?? Span(
          class: [Kit.stripPicture], fileID: fileID, line: line)
      return A(
        href: href, class: [Kit.stripItem],
        aria: href != nil && href == current
          ? ARIA(current: .true, fileID: fileID, line: line) : nil,
        dataset: unused
          ? [DataAttribute(name: "state", value: "unused", fileID: fileID, line: line)] : [],
        children: [drawn] + site.optionalSpan(Kit.stripLabel, words: label)
          + site.optionalSpan(Kit.stripDetail, words: detail)
          + site.optionalSpan(Kit.stripTip, words: tip) + (mark?.markup(at: site) ?? []),
        fileID: fileID, line: line)
    }
  }

  public struct Picture: Sendable {
    let markup: Img

    /// `crop:` is the part of a picture of another shape that shows.
    public init(
      src: URLValue, alt: Alt, crop: Crop = .center, fileID: StaticString = #fileID,
      line: UInt = #line
    ) {
      let site = CallSite(fileID: fileID, line: line)
      markup = Img(
        alt: alt.named("ConsoleStrip.Picture alt", at: site),
        src: src.named("ConsoleStrip.Picture src", at: site), loading: .lazy,
        class: [Kit.stripPicture],
        dataset: crop == .leading
          ? [DataAttribute(name: "crop", value: "leading", fileID: fileID, line: line)] : [],
        fileID: fileID, line: line)
    }
  }

  public enum Crop: Sendable {
    case center
    /// Its left edge, as where the face of a character sheet is.
    case leading
  }

  /// A dot on the cell's picture, and the words that say it aloud.
  public enum Mark: Sendable {
    /// It waits for the reader.
    case waiting(Words)
    /// Someone or something is at work on it.
    case working(Words)

    fileprivate func markup(at site: CallSite) -> [any Phrasing] {
      let (state, words) =
        switch self {
        case .waiting(let words):
          ("waiting", words.named("ConsoleStrip.Mark waiting", at: site))
        case .working(let words):
          ("working", words.named("ConsoleStrip.Mark working", at: site))
        }
      return [
        Span(
          class: [Kit.stripMark], role: .img,
          aria: ARIA(label: words, fileID: site.fileID, line: site.line),
          dataset: [
            DataAttribute(name: "state", value: state, fileID: site.fileID, line: site.line)
          ], fileID: site.fileID, line: site.line)
      ]
    }
  }

  /// How wide a cell is.
  public enum Size: Sendable, CaseIterable {
    /// 110px, eleven across a window of 1440px.
    case small
    /// 220px, six across it.
    case large

    var value: String {
      switch self {
      case .small: "sm"
      case .large: "lg"
      }
    }
  }
}
