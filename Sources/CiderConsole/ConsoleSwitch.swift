import CiderKit
public import TypedHTML

/// An on and off that takes effect as it is turned, by `hx:`; one of a form that a button sends is a ConsoleCheckbox.
public struct ConsoleSwitch: PhrasingPart {
  public let content: [any Phrasing]

  public init(
    label: Words, name: FormName, value: String? = nil, checked: Bool = false,
    disabled: Bool = false, id: ID? = nil, class: [Class] = [],
    aria: ARIA? = nil, hx: Hx? = nil, fileID: StaticString = #fileID, line: UInt = #line
  ) {
    let site = CallSite(fileID: fileID, line: line)
    // TypedHTML's refusal of blank Words cannot name the switch of no label, so the kit's stands in the label's place, where
    // check() takes it for the switch's name.
    var refused: [KitRefusal] = []
    if label.isBlank {
      site.refuse(
        "ConsoleSwitch label is blank: a switch whose words stand elsewhere, as in a table's column, is ConsoleSwitch(ariaLabel:name:)",
        into: &refused)
    }
    content = Self.content(
      label: refused.isEmpty ? [label.named("ConsoleSwitch label", at: site)] : refused,
      name: name, value: value, checked: checked, disabled: disabled, id: id,
      class: `class`, aria: aria, hx: hx, site: site)
  }

  /// A switch whose words stand elsewhere on the page, as in a table's column.
  public init(
    ariaLabel: Words, name: FormName, value: String? = nil, checked: Bool = false,
    disabled: Bool = false, id: ID? = nil, class: [Class] = [],
    hx: Hx? = nil, fileID: StaticString = #fileID, line: UInt = #line
  ) {
    let site = CallSite(fileID: fileID, line: line)
    content = Self.content(
      label: [], name: name, value: value, checked: checked, disabled: disabled,
      id: id, class: `class`,
      aria: ARIA(
        label: ariaLabel.named("ConsoleSwitch ariaLabel", at: site), fileID: fileID, line: line),
      hx: hx, site: site)
  }

  private static func content(
    label: [any Phrasing], name: FormName, value: String?, checked: Bool,
    disabled: Bool, id: ID?, class: [Class], aria: ARIA?, hx: Hx?, site: CallSite
  ) -> [any Phrasing] {
    let (fileID, line) = (site.fileID, site.line)
    let name = name.named("ConsoleSwitch name", at: site)
    let id = id?.named("ConsoleSwitch id", at: site)
    let `class` = `class`.map { $0.named("ConsoleSwitch class", at: site) }
    let hx = hx?.named("ConsoleSwitch hx", at: site)
    let track: [any Phrasing] = [
      Input(
        checked: checked, disabled: disabled, name: name, type: .checkbox, value: value, id: id,
        class: [Kit.switchInput] + `class`, role: .switch, aria: aria, hx: hx, fileID: fileID,
        line: line),
      Span(
        class: [Kit.switchTrack], aria: ARIA(hidden: true, fileID: fileID, line: line),
        fileID: fileID, line: line),
    ]
    return [
      Label(class: [Kit.switch], children: track + label, fileID: fileID, line: line)
    ]
  }
}
