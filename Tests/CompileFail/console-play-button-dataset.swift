// error: a page's data-* on a play button is its script's: scriptData: [ConsolePlayButton.ScriptData(name:value:)]
import CiderConsole
import TypedHTML

let button = ConsolePlayButton(
  ariaLabel: "Play", dataset: [DataAttribute(name: "clip", value: "7")])
