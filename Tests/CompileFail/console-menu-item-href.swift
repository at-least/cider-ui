// error: a menu item links by action: .link("/path"); .button(hx:), .command(_:for:) and .closed(because:) are buttons
import CiderConsole

let item = ConsoleMenu.Item(label: "Open", href: "/jobs")
