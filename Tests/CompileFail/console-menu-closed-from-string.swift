// error: because takes Words, not a String
import CiderConsole

let why = ["A run is under way."][0]

let item = ConsoleMenu.Item(label: "Delete", action: .closed(because: why))
