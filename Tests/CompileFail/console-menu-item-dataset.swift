// error: a page's data-* on a menu item is its script's: scriptData: [ConsoleMenu.Item.ScriptData(name:value:)]
import CiderConsole
import TypedHTML

let item = ConsoleMenu.Item(
  label: "Save", action: .button(), dataset: [DataAttribute(name: "variant", value: "x")])
