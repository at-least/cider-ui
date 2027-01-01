import CiderIcons
import CiderKit
public import TypedHTML

/// A video with the kit's controls over it: play in the middle, a bar of the scrubber, the captions and the full screen.
/// It has no volume of its own, as the system has one. It loads the kit's script by itself (decision 138), so a page gives
/// it nothing but a route for `ConsolePlayerScript.servedFiles`, and a server of the video that answers a `Range` request,
/// without which a browser cannot move in it.
public struct ConsolePlayer: FlowPart {
  /// The player and the tag that loads its script, built in the init (decision 85).
  public let content: [any Flow]
  /// The player without the tag, whose address changes with the script, for the examples (decision 78).
  package let markup: [any Flow]

  /// `title` is drawn over the top of the picture and names the player.
  public init(
    id: ID, title: Words, src: URLValue, poster: URLValue? = nil, labels: Labels,
    captions: Captions? = nil, class: [Class] = [], scriptData: [ScriptData] = [],
    fileID: StaticString = #fileID, line: UInt = #line
  ) {
    let site = CallSite(fileID: fileID, line: line)
    self.init(
      id: id.named("ConsolePlayer id", at: site),
      title: title.named("ConsolePlayer title", at: site), ariaLabel: nil,
      src: src.named("ConsolePlayer src", at: site),
      poster: poster?.named("ConsolePlayer poster", at: site), labels: labels, captions: captions,
      classes: `class`.map { $0.named("ConsolePlayer class", at: site) }, scriptData: scriptData,
      site: site)
  }

  /// A player whose title stands elsewhere on the page.
  public init(
    id: ID, ariaLabel: Words, src: URLValue, poster: URLValue? = nil, labels: Labels,
    captions: Captions? = nil, class: [Class] = [], scriptData: [ScriptData] = [],
    fileID: StaticString = #fileID, line: UInt = #line
  ) {
    let site = CallSite(fileID: fileID, line: line)
    self.init(
      id: id.named("ConsolePlayer id", at: site), title: nil,
      ariaLabel: ariaLabel.named("ConsolePlayer ariaLabel", at: site),
      src: src.named("ConsolePlayer src", at: site),
      poster: poster?.named("ConsolePlayer poster", at: site), labels: labels, captions: captions,
      classes: `class`.map { $0.named("ConsolePlayer class", at: site) }, scriptData: scriptData,
      site: site)
  }

  private init(
    id: ID, title: Words?, ariaLabel: Words?, src: URLValue, poster: URLValue?, labels: Labels,
    captions: Captions?, classes: [Class], scriptData: [ScriptData], site: CallSite
  ) {
    let (fileID, line) = (site.fileID, site.line)
    let titleID = id.extended(by: "-title", fileID: fileID, line: line)
    let captionsID = id.extended(by: "-captions", fileID: fileID, line: line)
    // Firefox makes a video a stop of the keyboard though it has no controls of its own
    let video = Video(
      poster: poster, preload: .metadata,
      playsinline: true, class: [Kit.playerVideo], tabindex: -1,
      resource: .src(src),
      tracks: captions?.tracks.map(\.markup) ?? [], fileID: fileID, line: line)
    let children: [any Flow] =
      [
        video,
        Self.overlay(
          title: title, titleID: titleID, captionsID: captionsID, labels: labels,
          captions: captions,
          site: site),
      ]
      + (captions.map { [$0.menu(id: captionsID)] } ?? [])
      + (captions?.refused ?? []) + scriptData.flatMap(\.refused)
    let aria =
      ariaLabel.map { ARIA(label: $0, fileID: fileID, line: line) }
      ?? ARIA(labelledby: [titleID], fileID: fileID, line: line)
    func player(of scripts: [any Flow]) -> Div {
      Div(
        id: id, class: [Kit.player] + classes, role: .group, aria: aria,
        dataset: scriptData.compactMap(\.attribute), children: children + scripts, fileID: fileID,
        line: line)
    }
    markup = [player(of: [])]
    content = [
      player(of: [
        Script(src: URLValue(ConsolePlayerScript.path), type: "module", fileID: fileID, line: line)
      ])
    ]
  }

  /// What a control's press does, or the scrubber's name, for whoever cannot see the glyph.
  public struct Labels: Sendable {
    let play: Words
    let pause: Words
    let scrubber: Words
    let fullScreen: Words
    let exitFullScreen: Words

    public init(
      play: Words, pause: Words, scrubber: Words, fullScreen: Words, exitFullScreen: Words,
      fileID: StaticString = #fileID, line: UInt = #line
    ) {
      let site = CallSite(fileID: fileID, line: line)
      self.play = play.named("ConsolePlayer.Labels play", at: site)
      self.pause = pause.named("ConsolePlayer.Labels pause", at: site)
      self.scrubber = scrubber.named("ConsolePlayer.Labels scrubber", at: site)
      self.fullScreen = fullScreen.named("ConsolePlayer.Labels fullScreen", at: site)
      self.exitFullScreen = exitFullScreen.named("ConsolePlayer.Labels exitFullScreen", at: site)
    }
  }

  /// The video's captions and the menu that chooses one of them, or none.
  public struct Captions: Sendable {
    let ariaLabel: Words
    let off: Words
    let tracks: [Track]
    let shown: Int?
    let refused: [KitRefusal]
    let site: CallSite

    /// `ariaLabel` names the button that opens the menu, and `off` is the menu's item for no captions, the one chosen
    /// where `shown:` is nil. `shown` is the place among the tracks, from 0, of the one shown from the start.
    public init(
      ariaLabel: Words, off: Words, track: Track, otherTracks: [Track] = [], shown: Int? = nil,
      fileID: StaticString = #fileID, line: UInt = #line
    ) {
      let site = CallSite(fileID: fileID, line: line)
      self.ariaLabel = ariaLabel.named("ConsolePlayer.Captions ariaLabel", at: site)
      self.off = off.named("ConsolePlayer.Captions off", at: site)
      self.tracks = [track] + otherTracks
      self.shown = shown
      var refused: [KitRefusal] = []
      if let shown, !tracks.indices.contains(shown) {
        site.refuse(
          "ConsolePlayer.Captions shown \(shown): no track is at that place; the first of the \(tracks.count) is 0, and nil shows none",
          into: &refused)
      }
      self.refused = refused
      self.site = site
    }

    fileprivate func menu(id: ID) -> ConsoleMenu {
      let (fileID, line) = (site.fileID, site.line)
      func item(_ label: Words, place: Int?, lang: LanguageTag? = nil) -> ConsoleMenu.Item {
        ConsoleMenu.Item(
          named: label, action: .button(), checked: place == shown, lang: lang,
          dataset: [
            DataAttribute(
              name: ConsolePlayer.track, value: place.map { "\($0)" } ?? "", fileID: fileID,
              line: line)
          ], site: site)
      }
      return ConsoleMenu(
        id: id,
        column: ConsoleMenu.Column(
          item: item(off, place: nil),
          otherItems: tracks.enumerated().map { place, track in
            item(track.label, place: place, lang: track.lang)
          }, fileID: fileID, line: line), fileID: fileID, line: line)
    }
  }

  /// One WebVTT file. Its `label` is written in its own language, `srclang`, a language tag.
  public struct Track: Sendable {
    let label: Words
    let lang: LanguageTag
    let markup: TypedHTML.Track

    /// `srclang` is a `String` and not a `LanguageTag`, as TypedHTML's `Track` takes no srclang and its `LanguageTag`
    /// keeps its text (decision 92): the tag is made here for the menu item's `lang:`, which refuses an ill-formed one at
    /// this line (decision 131), and the `<track>` is written the text as given.
    public init(
      label: Words, srclang: String, src: URLValue, fileID: StaticString = #fileID,
      line: UInt = #line
    ) {
      let site = CallSite(fileID: fileID, line: line)
      self.label = label.named("ConsolePlayer.Track label", at: site)
      lang = LanguageTag("\(srclang)").named("ConsolePlayer.Track srclang", at: site)
      markup = TypedHTML.Track(
        label: self.label, src: src.named("ConsolePlayer.Track src", at: site),
        attributes: [Attribute(name: "srclang", value: srclang, fileID: fileID, line: line)],
        fileID: fileID, line: line)
    }
  }

  /// A page's `data-*` on the player, for its own script (decision 96). Refused are the names the kit's script writes on
  /// a player and console-player.css draws by: `data-state`, as the video plays, and `data-controls`, as the controls
  /// still; and the names the markup writes on the player's own parts, by which the script finds them:
  /// `data-player-part` and `data-player-track`.
  public struct ScriptData: Sendable {
    let attribute: DataAttribute?
    let refused: [KitRefusal]

    public init(
      name: StaticString, value: String, fileID: StaticString = #fileID, line: UInt = #line
    ) {
      var refused: [KitRefusal] = []
      attribute = CallSite(fileID: fileID, line: line).scriptData(
        name: name, value: value, typeName: "ConsolePlayer.ScriptData", owner: "the player",
        setters: Self.setters, refusing: &refused)
      self.refused = refused
    }

    /// The state the page's script writes as the player plays, for the example of it (decision 78): the public init
    /// refuses the name.
    package static let playing = ScriptData(
      attribute: DataAttribute(name: ConsolePlayer.state, value: "\(ConsolePlayer.playing)"))

    private init(attribute: DataAttribute?) {
      self.attribute = attribute
      self.refused = []
    }

    private static let setters = [
      ConsolePlayer.state.description: "its script, as the video plays",
      ConsolePlayer.controls.description: "its script, as the controls hide and show",
      ConsolePlayer.part.description: "its markup, on the parts its script finds by it",
      ConsolePlayer.track.description: "its markup, on the captions' items its script finds by it",
    ]
  }

  /// The picture's own controls over it: the title, the play button, the cue and the bar.
  private static func overlay(
    title: Words?, titleID: ID, captionsID: ID, labels: Labels, captions: Captions?, site: CallSite
  ) -> Div {
    let (fileID, line) = (site.fileID, site.line)
    var overlay: [any Flow] = []
    if let title {
      overlay.append(
        P(id: titleID, class: [Kit.playerTitle], children: [title], fileID: fileID, line: line))
    }
    overlay += [
      Button(
        type: .button, class: [Kit.playerPlay],
        children: [
          Lucide.play(class: [Kit.playerPaused], fileID: fileID, line: line),
          Lucide.pause(class: [Kit.playerPlaying], fileID: fileID, line: line),
          words(labels.play, when: Kit.playerPaused, site: site),
          words(labels.pause, when: Kit.playerPlaying, site: site),
        ], fileID: fileID, line: line),
      Div(
        class: [Kit.playerCaptions],
        children: [P(class: [Kit.playerCue], children: [], fileID: fileID, line: line)],
        fileID: fileID, line: line),
      bar(captionsID: captionsID, labels: labels, captions: captions, site: site),
    ]
    return Div(class: [Kit.playerOverlay], children: overlay, fileID: fileID, line: line)
  }

  private static func bar(captionsID: ID, labels: Labels, captions: Captions?, site: CallSite)
    -> Div
  {
    let (fileID, line) = (site.fileID, site.line)
    var buttons: [any Phrasing] = []
    if let captions {
      buttons.append(
        Button(
          popovertarget: captionsID, type: .button, class: [Kit.playerButton],
          aria: ARIA(label: captions.ariaLabel, fileID: fileID, line: line),
          children: [Lucide.captions(fileID: fileID, line: line)], fileID: fileID, line: line))
    }
    buttons.append(
      Button(
        type: .button, class: [Kit.playerButton], dataset: [part(Self.fullScreen, site: site)],
        children: [
          Lucide.maximize2(class: [Kit.playerEnter], fileID: fileID, line: line),
          Lucide.minimize2(class: [Kit.playerExit], fileID: fileID, line: line),
          words(labels.fullScreen, when: Kit.playerEnter, site: site),
          words(labels.exitFullScreen, when: Kit.playerExit, site: site),
        ], fileID: fileID, line: line))
    return Div(
      class: [Kit.playerBar],
      children: [
        Div(class: [Kit.playerButtons], children: buttons, fileID: fileID, line: line),
        Div(
          class: [Kit.playerProgress],
          children: [
            Input(
              max: "0", min: "0", step: "any", type: .range, value: "0",
              class: [Kit.playerScrubber],
              aria: ARIA(
                label: labels.scrubber, valuetext: "0:00", fileID: fileID, line: line),
              fileID: fileID, line: line),
            Span(
              dataset: [part(Self.elapsed, site: site)], children: ["0:00"], fileID: fileID,
              line: line),
            Span(
              dataset: [part(Self.remaining, site: site)], children: ["-0:00"], fileID: fileID,
              line: line),
          ], fileID: fileID, line: line),
      ], fileID: fileID, line: line)
  }

  /// A button's name is its words for the state it is in, so the script changes no label.
  private static func words(_ label: Words, when state: Class, site: CallSite) -> Span {
    Span(
      class: [Kit.playerWords, state], children: [label], fileID: site.fileID, line: site.line)
  }

  private static func part(_ name: StaticString, site: CallSite) -> DataAttribute {
    DataAttribute(name: Self.part, value: "\(name)", fileID: site.fileID, line: site.line)
  }

  /// What the script finds the parts by that no rule draws.
  static let part: StaticString = "player-part"
  static let fullScreen: StaticString = "full-screen"
  static let elapsed: StaticString = "elapsed"
  static let remaining: StaticString = "remaining"
  /// The data the script writes on the player, and reads on the captions' items.
  static let state: StaticString = "state"
  static let playing: StaticString = "playing"
  static let controls: StaticString = "controls"
  static let hidden: StaticString = "hidden"
  static let track: StaticString = "player-track"

  /// Decision 138: `swift run examples` writes it to dist/console-player.js, which `swift run generate` serves as
  /// `ConsolePlayerScript`. It holds no state but the timers: `draw` reads the video and the captions' menu and writes the
  /// player as they stand, after each of their events, and wakes the player where the state it drew is a new one, so the
  /// still starts and ends with `data-state` itself (a browser fires `play` and `pause` after it has moved the video, and
  /// another of its events may come first and draw the new state). It listens on the document, where a media event passes
  /// on its way down though it does not bubble, so a player that a request swaps in works as one of the page's first markup.
  package static let script = """
    // Code generated by `swift run examples` from Sources/CiderConsole/ConsolePlayer.swift (decision 138). DO NOT EDIT.
    const stillFor = 3000;
    const timers = new WeakMap();

    function playerOf(event) {
      return event.target instanceof Element ? event.target.closest(".\(Kit.player.name)") : null;
    }

    // the player's part of that selector that the event is in: one that the player is, or stands in, is the page's
    function partOf(player, event, selector) {
      const part = event.target.closest(selector);
      return part !== null && part !== player && player.contains(part) ? part : null;
    }

    function clock(seconds) {
      const [hours, minutes] = [Math.floor(seconds / 3600), Math.floor(seconds / 60) % 60];
      const left = String(Math.floor(seconds) % 60).padStart(2, "0");
      return hours > 0 ? `${hours}:${String(minutes).padStart(2, "0")}:${left}` : `${minutes}:${left}`;
    }

    function draw(player) {
      const video = player.querySelector(".\(Kit.playerVideo.name)");
      const wasPlaying = player.hasAttribute("data-\(state)");
      const length = Number.isFinite(video.duration) ? video.duration : 0;
      if (video.paused) {
        player.removeAttribute("data-\(state)");
      } else {
        player.setAttribute("data-\(state)", "\(playing)");
      }
      // the still follows the state as it is drawn, from whichever event: a browser fires play and pause after it has moved
      // the video, and a timeupdate or a cuechange may come first and draw the new state, or after the still has ended
      if (wasPlaying === video.paused) {
        wake(player);
      }
      const scrubber = player.querySelector(".\(Kit.playerScrubber.name)");
      scrubber.max = String(length);
      scrubber.value = String(video.currentTime);
      scrubber.setAttribute("aria-valuetext", clock(video.currentTime));
      const played = length > 0 ? (100 * video.currentTime) / length : 0;
      scrubber.style.setProperty("--\(Kit.player.name)-value", `${played}%`);
      player.querySelector("[data-\(part)=\(elapsed)]").textContent = clock(video.currentTime);
      const left = Math.max(0, Math.floor(length) - Math.floor(video.currentTime));
      player.querySelector("[data-\(part)=\(remaining)]").textContent = `-${clock(left)}`;
      player.querySelector("[data-\(part)=\(fullScreen)]").hidden = !document.fullscreenEnabled;
      drawCaptions(player, video);
    }

    // a track is hidden to the browser, which then reads its cues and draws none: the player draws them
    function drawCaptions(player, video) {
      const chosen = player.querySelector('[data-\(track)][aria-pressed="true"]')?.getAttribute("data-\(track)");
      const cue = player.querySelector(".\(Kit.playerCue.name)");
      const lines = [];
      for (const [place, element] of video.querySelectorAll("track").entries()) {
        const mode = String(place) === chosen ? "hidden" : "disabled";
        if (element.track.mode !== mode) {
          element.track.mode = mode;
        }
        if (mode === "hidden") {
          cue.lang = element.srclang;
          for (const active of element.track.activeCues ?? []) {
            lines.push(...(lines.length > 0 ? ["\\n"] : []), active.getCueAsHTML());
          }
        }
      }
      cue.replaceChildren(...lines);
    }

    function wake(player) {
      clearTimeout(timers.get(player));
      player.removeAttribute("data-\(controls)");
      if (player.hasAttribute("data-\(state)")) {
        timers.set(
          player,
          setTimeout(() => hide(player), stillFor),
        );
      }
    }

    function hide(player) {
      if (player.hasAttribute("data-\(state)")) {
        player.setAttribute("data-\(controls)", "\(hidden)");
      }
    }

    function toggle(video) {
      if (video.paused) {
        video.play();
      } else {
        video.pause();
      }
    }

    // a finger has no still pointer to wait for: its tap on the picture shows the controls, or hides them while it plays.
    // The click that may follow is stopped, as it could fall on the control that the tap has just shown; the end of a
    // scroll cannot be stopped, and is no tap
    document.addEventListener("touchend", (event) => {
      const player = playerOf(event);
      if (player === null || !event.cancelable || !event.target.matches(".\(Kit.playerOverlay.name)")) {
        return;
      }
      event.preventDefault();
      if (player.hasAttribute("data-\(controls)")) {
        wake(player);
      } else {
        hide(player);
      }
    });

    // a finger's press on a control is no pointer event the wake above hears, so a click in the player shows the controls
    // and starts their still again: the picture's tap under a finger is stopped above, and a mouse's press woke already
    document.addEventListener("click", (event) => {
      const player = playerOf(event);
      if (player === null) {
        return;
      }
      wake(player);
      const video = player.querySelector(".\(Kit.playerVideo.name)");
      const chosen = partOf(player, event, "[data-\(track)]");
      if (event.target.matches(".\(Kit.playerOverlay.name)")) {
        toggle(video);
      } else if (partOf(player, event, ".\(Kit.playerPlay.name)")) {
        toggle(video);
      } else if (partOf(player, event, "[data-\(part)=\(fullScreen)]")) {
        if (document.fullscreenElement === player) {
          document.exitFullscreen();
        } else {
          player.requestFullscreen();
        }
      } else if (chosen) {
        for (const item of player.querySelectorAll("[data-\(track)]")) {
          item.setAttribute("aria-pressed", String(item === chosen));
        }
        draw(player);
      }
    });

    document.addEventListener("input", (event) => {
      const player = playerOf(event);
      if (player !== null && event.target.matches(".\(Kit.playerScrubber.name)")) {
        player.querySelector(".\(Kit.playerVideo.name)").currentTime = Number(event.target.value);
        draw(player);
        wake(player);
      }
    });

    for (const type of ["pointermove", "pointerdown", "keydown"]) {
      document.addEventListener(type, (event) => {
        const player = playerOf(event);
        if (player !== null && event.pointerType !== "touch") {
          wake(player);
        }
      });
    }

    for (const type of ["play", "pause", "loadedmetadata", "durationchange", "timeupdate", "seeked", "emptied", "cuechange"]) {
      document.addEventListener(
        type,
        (event) => {
          const player = playerOf(event);
          if (player !== null) {
            draw(player);
          }
        },
        true,
      );
    }

    for (const player of document.querySelectorAll(".\(Kit.player.name)")) {
      draw(player);
    }

    """
}
