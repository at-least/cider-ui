// error: a page's data-* on a player is its script's: scriptData: [ConsolePlayer.ScriptData(name:value:)]
import CiderConsole
import TypedHTML

let player = ConsolePlayer(
  id: "film", title: "The boat", src: "/boat.mp4",
  labels: ConsolePlayer.Labels(
    play: "Play", pause: "Pause", scrubber: "Position", fullScreen: "Full screen",
    exitFullScreen: "Exit full screen"),
  dataset: [DataAttribute(name: "clip", value: "7")])
