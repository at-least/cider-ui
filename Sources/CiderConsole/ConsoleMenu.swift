import CiderIcons
import CiderKit
public import TypedHTML

/// A popover of actions or of choices, opened with no script by `ConsoleButton(action: .command(.togglePopover, for: id))`.
/// It has no `role="menu"`, which promises the arrow keys a script would have to bring: its items are links and buttons,
/// reached by Tab (decision 137).
public struct ConsoleMenu: FlowPart {
  public let content: [any Flow]

  public init(
    id: ID, column: Column, otherColumns: [Column] = [], class: [Class] = [],
    fileID: StaticString = #fileID, line: UInt = #line
  ) {
    let site = CallSite(fileID: fileID, line: line)
    let id = id.named("ConsoleMenu id", at: site)
    let columns = [column] + otherColumns
    content = [
      Div(
        id: id, class: [Kit.popover] + `class`.map { $0.named("ConsoleMenu class", at: site) },
        popover: .auto,
        children: [
          Div(
            class: [Kit.menuColumns],
            children: columns.enumerated().map { place, column in
              column.markup(of: id, place: place)
            }, fileID: fileID, line: line)
        ], fileID: fileID, line: line),
      columns.flatMap(\.items).flatMap(\.refused),
    ]
  }

  public struct Column: Sendable {
    let title: Words?
    let items: [Item]
    let site: CallSite

    public init(
      title: Words? = nil, item: Item, otherItems: [Item] = [], fileID: StaticString = #fileID,
      line: UInt = #line
    ) {
      let site = CallSite(fileID: fileID, line: line)
      self.title = title?.named("ConsoleMenu.Column title", at: site)
      self.items = [item] + otherItems
      self.site = site
    }

    fileprivate func markup(of menu: ID, place: Int) -> Div {
      let (fileID, line) = (site.fileID, site.line)
      let written = items.map { $0.markup(of: menu) as any Flow }
      guard let title else {
        return Div(class: [Kit.menu], children: written, fileID: fileID, line: line)
      }
      let titleID = menu.extended(by: "-title-\(place + 1)", fileID: fileID, line: line)
      return Div(
        class: [Kit.menu], role: .group,
        aria: ARIA(labelledby: [titleID], fileID: fileID, line: line),
        children: [
          P(
            id: titleID, class: [Kit.menuTitle], children: [title], fileID: fileID, line: line)
        ] + written, fileID: fileID, line: line)
    }
  }

  public struct Item: Sendable {
    let label: Words
    let action: Action
    let checked: Bool?
    let lang: LanguageTag?
    let id: ID?
    let dataset: [DataAttribute]
    /// Decision 131: nil where refused, and the item links nowhere.
    let href: URLValue?
    let site: CallSite
    let refused: [KitRefusal]

    /// `checked:` says whether the item is the one chosen of its column; nil is an item that is no choice, which leaves no
    /// room for a check mark. `lang:` is the label's language, where it is not the page's: it is written on the label
    /// alone, as a closed item's reason is in the page's.
    public init(
      label: Words, action: Action, checked: Bool? = nil, lang: LanguageTag? = nil, id: ID? = nil,
      scriptData: [ScriptData] = [], fileID: StaticString = #fileID,
      line: UInt = #line
    ) {
      let site = CallSite(fileID: fileID, line: line)
      self.init(
        named: label.named("ConsoleMenu.Item label", at: site), action: action, checked: checked,
        lang: lang?.named("ConsoleMenu.Item lang", at: site),
        id: id?.named("ConsoleMenu.Item id", at: site), dataset: scriptData.map(\.attribute),
        site: site)
    }

    /// An item whose values have their names already, and whose `data-*` is a part's own: one that writes a menu of its
    /// own, as the player's captions, names them for its own parameters, which are what the page gave.
    init(
      named label: Words, action: Action, checked: Bool?, lang: LanguageTag?, id: ID? = nil,
      dataset: [DataAttribute], site: CallSite
    ) {
      var refused: [KitRefusal] = []
      if case .link(let href) = action {
        self.href = site.linkTarget(href, named: "ConsoleMenu.Item link", refusing: &refused)
      } else {
        self.href = nil
      }
      self.label = label
      self.action = action
      self.checked = checked
      self.lang = lang
      self.id = id
      self.dataset = dataset
      self.site = site
      self.refused = refused
    }

    fileprivate func markup(of menu: ID) -> any Phrasing {
      let (fileID, line) = (site.fileID, site.line)
      let labelled: any Phrasing =
        lang.map { Span(lang: $0, children: [label], fileID: fileID, line: line) } ?? label
      var words: [any Phrasing] = [labelled]
      if case .closed(let because) = action {
        words += site.optionalSpan(
          Kit.menuReason, words: because.named("ConsoleMenu.Item closed(because:)", at: site))
      }
      var children: [any Phrasing] = [
        Span(class: [Kit.menuLabel], children: words, fileID: fileID, line: line)
      ]
      if checked != nil {
        children.insert(Lucide.check(class: [Kit.menuCheck], fileID: fileID, line: line), at: 0)
      }
      let pressed: ARIATristate? = checked.map { $0 ? .true : .false }
      switch action {
      case .link:
        return A(
          href: href, id: id, class: [Kit.menuItem],
          aria: checked == true ? ARIA(current: .true, fileID: fileID, line: line) : nil,
          dataset: dataset, children: children, fileID: fileID, line: line)
      case .button(let hx):
        return Button(
          popovertarget: menu, popovertargetaction: .hide, type: .button, id: id,
          class: [Kit.menuItem],
          aria: pressed.map { ARIA(pressed: $0, fileID: fileID, line: line) },
          hx: hx?.named("ConsoleMenu.Item .button(hx:)", at: site), dataset: dataset,
          children: children, fileID: fileID, line: line)
      case .command(let command, let target):
        return Button(
          command: command,
          commandfor: target.named("ConsoleMenu.Item .command(for:)", at: site), type: .button,
          id: id, class: [Kit.menuItem],
          aria: pressed.map { ARIA(pressed: $0, fileID: fileID, line: line) }, dataset: dataset,
          children: children, fileID: fileID, line: line)
      case .closed:
        return Button(
          type: .button, id: id, class: [Kit.menuItem],
          aria: ARIA(disabled: true, pressed: pressed, fileID: fileID, line: line),
          dataset: dataset, children: children, fileID: fileID, line: line)
      }
    }

    /// Refuses no name: console-menu.css selects no `data-*`. The one the player's captions write on their items,
    /// `data-player-track`, is read from inside the player, where a page places no menu of its own.
    public struct ScriptData: Sendable {
      let attribute: DataAttribute

      public init(
        name: StaticString, value: String, fileID: StaticString = #fileID, line: UInt = #line
      ) {
        attribute = DataAttribute(name: name, value: value, fileID: fileID, line: line)
      }
    }
  }

  public enum Action: Sendable {
    case link(URLValue)
    /// A press closes the menu too.
    case button(hx: Hx? = nil)
    /// A dialog that it opens closes the menu, as the browser does.
    case command(ButtonCommand, for: ID)
    /// It does nothing, and says why.
    case closed(because: Words)
  }
}
