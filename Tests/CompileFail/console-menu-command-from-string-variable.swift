// error: 'command(_:for:)' is unavailable: a command is TypedHTML's ButtonCommand, HTML's keyword: .command(.showModal, for: id), .close or .requestClose, or .custom("--name") for the page's script
import CiderConsole

let command = "show-modal"
let item = ConsoleMenu.Item(label: "Delete", action: .command(command, for: "confirm"))
