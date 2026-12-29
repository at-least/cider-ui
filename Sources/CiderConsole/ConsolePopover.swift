import CiderKit
public import TypedHTML

/// What a button opens beside itself with no script: `ConsoleButton(action: .command(.togglePopover, for: id))`. A press
/// outside or Escape closes it, and the browser gives the focus back to the button. A question that must be answered
/// first is a ConsoleDialog.
public struct ConsolePopover: FlowPart {
  public let content: [any Flow]

  public init(
    id: ID, children: [any Flow], class: [Class] = [], fileID: StaticString = #fileID,
    line: UInt = #line
  ) {
    let site = CallSite(fileID: fileID, line: line)
    content = [
      Div(
        id: id.named("ConsolePopover id", at: site),
        class: [Kit.popover] + `class`.map { $0.named("ConsolePopover class", at: site) },
        popover: .auto, children: children, fileID: fileID, line: line)
    ]
  }
}
