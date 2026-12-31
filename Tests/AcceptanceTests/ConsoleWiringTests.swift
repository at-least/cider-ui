import CiderConsole
import CiderIcons
import Foundation
import Testing
import TypedHTML

private func content(
  _ sections: [ConsoleSidebar.Section], current: URLValue? = nil
) -> ConsoleContent {
  ConsoleContent(
    sidebar: ConsoleSidebar(
      wordmark: "Acme", home: "/", section: sections[0], otherSections: Array(sections.dropFirst()),
      ariaLabel: "Console", skipLabel: "Skip to Content", openAriaLabel: "Menu",
      closeAriaLabel: "Close", current: current), title: "Jobs")
}

@Test func aConsolePageOfTheLightSchemeHoldsItsRootLightAndWritesOverlaysAfterTheContent() {
  let page = ConsolePage(
    lang: "en", scheme: .light, content: ConsoleContent(title: "Jobs"),
    overlays: [
      ConsoleDialog(id: "d", title: "T", action: ConsoleButton(label: "OK", action: .submit()))
    ])
  let got = page.document.render().html
  #expect(got.hasPrefix(#"<!DOCTYPE html><html class="cui-light" lang="en">"#), "got: \(got)")
  #expect(got.contains(#"</main></div><dialog id="d""#), "got: \(got)")
  #expect(got.contains(#"<body class="cui-console-page">"#), "got: \(got)")
}

@Test func aConsoleContentWritesItsBackLinkAndDetail() {
  let got = ConsoleContent(
    back: ConsoleContent.Back(label: "Jobs", href: "/jobs"), title: "Job 1", detail: "Ran today."
  )
  .render().html
  #expect(
    got.contains(#"<a href="/jobs" class="cui-console-link cui-console-link-back"><svg"#),
    "got: \(got)")
  #expect(got.contains("</svg>Jobs</a>"), "got: \(got)")
  #expect(got.contains(#"<p class="cui-console-header-detail">Ran today.</p>"#), "got: \(got)")
}

@Test func aSidebarWiresItsPopoverSkipLinkAndButtons() {
  let got = content([
    ConsoleSidebar.Section(item: ConsoleSidebar.Item(label: "Jobs", href: "/jobs"))
  ])
  .render().html
  #expect(
    got.contains(
      ##"<a href="#main" class="cui-console-button cui-console-sidebar-skip" data-variant="filled">Skip to Content</a>"##
    ), "got: \(got)")
  #expect(
    got.contains(
      #"<nav id="cui-console-sidebar" class="cui-console-sidebar" popover="auto" aria-label="Console">"#
    ), "got: \(got)")
  #expect(
    got.contains(
      #"<button popovertarget="cui-console-sidebar" popovertargetaction="hide" type="button" class="cui-console-button cui-console-button-icon cui-console-sidebar-close" autofocus aria-label="Close" data-variant="plain">"#
    ), "got: \(got)")
  #expect(
    got.contains(
      #"<button popovertarget="cui-console-sidebar" type="button" class="cui-console-button cui-console-button-icon cui-console-sidebar-open" aria-label="Menu" data-variant="plain">"#
    ), "got: \(got)")
}

@Test func aSidebarMarksTheCurrentItemAndTitlesOrRulesItsSections() {
  let got = content(
    [
      ConsoleSidebar.Section(item: ConsoleSidebar.Item(label: "Jobs", href: "/jobs")),
      ConsoleSidebar.Section(item: ConsoleSidebar.Item(label: "Logs", href: "/logs")),
      ConsoleSidebar.Section(
        title: "Admin", item: ConsoleSidebar.Item(label: "Users", href: "/users")),
    ], current: "/logs"
  )
  .render().html
  #expect(
    got.contains(
      #"<div class="cui-console-sidebar-body cui-console-sidebar-menu"><a href="/jobs" class="cui-console-sidebar-menu-item"><span class="cui-console-sidebar-menu-label">Jobs</span></a><hr class="cui-console-sidebar-menu-rule"><a href="/logs" class="cui-console-sidebar-menu-item" aria-current="page"><span class="cui-console-sidebar-menu-label">Logs</span></a><p class="cui-console-sidebar-menu-title">Admin</p><a href="/users" class="cui-console-sidebar-menu-item">"#
    ), "got: \(got)")
}

@Test func aSidebarSectionOfARecordsBlankTitleIsWrittenAsOneOfNoTitle() {
  let jobs = ConsoleSidebar.Item(label: "Jobs", href: "/jobs")
  let logs = ConsoleSidebar.Item(label: "Logs", href: "/logs")
  let blank = String(repeating: " ", count: 2)
  let got = content([
    ConsoleSidebar.Section(title: Words(blank), item: jobs),
    ConsoleSidebar.Section(title: Words(blank), item: logs),
  ])
  .render().html
  #expect(
    got.contains(
      #"<div class="cui-console-sidebar-body cui-console-sidebar-menu"><a href="/jobs" class="cui-console-sidebar-menu-item"><span class="cui-console-sidebar-menu-label">Jobs</span></a><hr class="cui-console-sidebar-menu-rule"><a href="/logs" class="cui-console-sidebar-menu-item"><span class="cui-console-sidebar-menu-label">Logs</span></a></div>"#
    ), "got: \(got)")
}

@Test func tabsMarkTheCurrentTab() {
  let got = ConsoleTabs(
    ariaLabel: "Project", tab: ConsoleTabs.Tab(label: "Overview", href: "/"),
    otherTabs: [ConsoleTabs.Tab(label: "Issues", href: "/issues")], current: "/issues"
  )
  .render().html
  #expect(
    got
      == #"<nav class="cui-console-tabs" aria-label="Project"><a href="/" class="cui-console-tab">Overview</a><a href="/issues" class="cui-console-tab" aria-current="page">Issues</a></nav>"#,
    "got: \(got)")
}

@Test func aConsoleButtonWritesItsColorSizeVariantAndCommand() {
  let got = ConsoleButton(
    label: "Delete", action: .command(.showModal, for: "confirm"), variant: .plain,
    size: .small, destructive: true
  )
  .render().html
  #expect(
    got
      == #"<button command="show-modal" commandfor="confirm" type="button" class="cui-console-button" data-color="error" data-variant="plain" data-size="sm">Delete</button>"#,
    "got: \(got)")
}

@Test func eachCommandWritesHTMLsKeyword() {
  let commands: [(ButtonCommand, String)] = [
    (.showModal, "show-modal"), (.close, "close"), (.requestClose, "request-close"),
    (.custom("--archive"), "--archive"),
  ]
  for (command, keyword) in commands {
    let got = ConsoleButton(label: "Go", action: .command(command, for: "dialog")).render().html
    #expect(
      got
        == #"<button command="\#(keyword)" commandfor="dialog" type="button" class="cui-console-button">Go</button>"#,
      "got: \(got)")
  }
}

@Test func aConsoleFieldWiresItsErrorLineAndSelect() {
  let got = ConsoleField(
    label: "Course", error: "Pick one.", id: "course", control: .select(options: []),
    disabled: true, required: true
  )
  .render().html
  #expect(
    got.hasPrefix(
      #"<div class="cui-console-field"><label for="course" class="cui-console-field-label">Course</label><span class="cui-console-select"><select disabled name="course" required id="course" class="cui-console-field-input" aria-describedby="course-error" aria-invalid="true"></select><svg"#
    ), "got: \(got)")
  #expect(got.contains(#"class="cui-console-select-chevron""#), "got: \(got)")
  #expect(
    got.hasSuffix(
      #"</span><p id="course-error" class="cui-console-field-error">Pick one.</p></div>"#),
    "got: \(got)")
  let note = ConsoleField(label: "Note", id: "note", control: .textarea(), disabled: true).render()
    .html
  #expect(note.contains(#"<textarea disabled name="note" id="note""#), "got: \(note)")
}

@Test func aConsoleFieldOfAnEmptyNameIsRefused() {
  let line = #line + 1
  let part = ConsoleField(label: "Name", id: "name", control: .input(), name: "")
  let got = written(part)
  #expect(
    got.checked.contains { $0.isAt(#fileID, line, rule: "ConsoleField name: FormName", value: "") },
    "\(got.checked)")
  #expect(
    got.rendered.contains {
      $0.isAt(#fileID, line, rule: "ConsoleField name: FormName", value: "")
    },
    "\(got.rendered)")
  #expect(!got.html.isEmpty)
}

@Test func aDialogsBodyIsTheIDItsDescriptionNames() {
  let got = ConsoleDialog(
    id: "d", title: "Delete?", children: [P(children: ["Gone for good."])],
    action: ConsoleButton(label: "OK", action: .submit())
  )
  .render().html
  #expect(
    got.contains(
      #"<div id="d-body"><p>Gone for good.</p></div><form method="dialog" class="cui-console-dialog-actions">"#
    ), "got: \(got)")
}

@Test func aTableWritesItsHeadersScopeFiguresLabelsAndEmptyCells() {
  let table = ConsoleTable(
    column: ConsoleTableColumn<Int>(label: "Job") {
      ConsoleTableCell(label: "#\($0)", href: URLValue("/jobs/\($0)"))
    },
    otherColumns: [ConsoleTableColumn<Int>(label: "Count", isFigure: true) { _ in nil }],
    rows: [1]
  )
  .render().html
  #expect(
    table
      == #"<table class="cui-console-table" data-stack=""><thead><tr><th scope="col">Job</th><th scope="col" class="cui-console-table-figure">Count</th></tr></thead><tbody><tr><td><a href="/jobs/1" class="cui-console-table-link">#1</a></td><td class="cui-console-table-figure" data-label="Count">—</td></tr></tbody></table>"#,
    "got: \(table)")
}

private func jobs(_ body: ConsoleTableBody) -> ConsoleTable<Int> {
  ConsoleTable(
    column: ConsoleTableColumn<Int>(label: "Job") { "#\($0)" },
    otherColumns: [ConsoleTableColumn<Int>(label: "Count", isFigure: true) { "\($0 * 2)" }],
    rows: [1, 2], body: body)
}

private let swapReplies = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
  .appendingPathComponent("../../browser/swap")

/// Decision 124: the replies that browser/swap/swap.spec.ts serves, each a line of words and a table's body.
@Test(arguments: [("reply.html", "jobs"), ("reply-of-an-empty-id.html", "")] as [(String, ID)])
func eachReplyTheBrowsersSwapIsTheKits(file: String, id: ID) throws {
  let line = P(children: ["1 job queued."])
  let table = ConsoleTable(
    column: ConsoleTableColumn<String>(label: "Job") { $0 }, rows: ["Report"],
    body: ConsoleTableBody(
      id: id,
      hx: Hx(request: .get("/polled-after"), trigger: [.every(.milliseconds(100))])))
  let got = line.render().html + table.bodySwap.render().html + "\n"
  let served = try String(contentsOf: swapReplies.appending(path: file), encoding: .utf8)
  #expect(got == served, "write browser/swap/\(file) as the kit writes it")
}

/// Decision 124.
@Test(arguments: [
  ConsoleTableBody(id: "jobs"), ConsoleTableBody(id: "jobs", class: ["mt-4", "bg-alt"]),
  ConsoleTableBody(
    id: "jobs",
    hx: Hx(request: .get("/jobs"), swap: HxSwap(.outerHTML), trigger: [.every(.seconds(5))])),
])
func aTablesSwapIsItsOwnBodyButForTheSwap(body: ConsoleTableBody) throws {
  let table = jobs(body)
  let whole = table.render().html
  let start = try #require(whole.range(of: "<tbody"))
  let end = try #require(whole.range(of: "</tbody>"))
  let swap = table.bodySwap.render()
  #expect(
    swap.html.replacing(#" hx-swap-oob="true""#, with: "")
      == "<template>\(whole[start.lowerBound..<end.upperBound])</template>")
  #expect(swap.html.split(separator: #"hx-swap-oob="true""#).count == 2, "got: \(swap.html)")
  #expect(table.bodySwap.check() + swap.refusals == [])
}

/// Decision 124.
@Test func aTablesSwapWritesItsBodyInATemplate() {
  let got = ConsoleTable(
    column: ConsoleTableColumn<Int>(label: "Job") { "#\($0)" }, rows: [1],
    body: ConsoleTableBody(id: "jobs")
  ).bodySwap.render().html
  #expect(
    got
      == #"<template><tbody id="jobs" hx-swap-oob="true"><tr><td>#1</td></tr></tbody></template>"#,
    "got: \(got)")
}

@Test func aChartOfABarAboveZeroHidesItsScaleAndAxisAndWritesNoEmptyWords() {
  let rendered = ConsoleChart(
    ariaLabel: "Events: 4", peakLabel: { "\($0) a day" }, empty: "None yet.",
    axis: ConsoleChart.Axis(start: "Mon", end: "Sun"),
    bars: [ConsoleChart.Bar(title: "Mon: 4", value: 4)]
  )
  .render()
  let got = rendered.html
  #expect(
    got.hasPrefix(#"<figure class="cui-console-chart" aria-label="Events: 4">"#), "got: \(got)")
  #expect(
    got.contains(
      #"<span class="cui-console-chart-scale" aria-hidden="true">4 a day</span><div class="cui-console-chart-plot">"#
    ), "got: \(got)")
  #expect(
    got.contains(
      #"</svg></div><span class="cui-console-chart-scale" aria-hidden="true" data-at="half">2</span><div class="cui-console-chart-axis""#
    ), "got: \(got)")
  #expect(!got.contains("cui-console-chart-empty"), "got: \(got)")
  #expect(!got.contains("None yet."), "got: \(got)")
  #expect(rendered.refusals == [])
  #expect(
    got.contains(
      #"<div class="cui-console-chart-axis" aria-hidden="true"><span>Mon</span><span>Sun</span></div>"#
    ), "got: \(got)")
}

@Test func anAxisOfAnEmptyStartIsRefused() {
  let line = #line + 1
  let part = owner(of: ConsoleChart.Axis(start: "", end: "Sun"))
  let got = written(part)
  #expect(
    got.checked.contains {
      $0.isAt(
        #fileID, line, rule: "ConsoleChart.Axis start: Words are empty or whitespace", value: "")
    }, "\(got.checked)")
  #expect(
    got.rendered.contains {
      $0.isAt(
        #fileID, line, rule: "ConsoleChart.Axis start: Words are empty or whitespace", value: "")
    }, "\(got.rendered)")
  #expect(!got.html.isEmpty)
}

@Test func aBadgeAndAStatusWriteTheirColorAndDetail() {
  #expect(
    P(children: [ConsoleBadge(label: "New", color: .success)]).render().html
      == #"<p><span class="cui-console-badge" data-color="success">New</span></p>"#)
  #expect(
    P(children: [ConsoleStatus(label: "Up", detail: "2 days", color: .success)]).render().html
      == #"<p><span class="cui-console-status" data-color="success"><span class="cui-console-status-mark"></span>Up</span><span class="cui-console-status-detail">2 days</span></p>"#
  )
}

@Test func anErrorBannerIsAnAlertAndEachColorItsGlyph() {
  let error = ConsoleBanner(color: .error, title: "Failed").render().html
  let warning = ConsoleBanner(color: .warning, title: "Slow").render().html
  #expect(
    error.hasPrefix(#"<div class="cui-console-banner" role="alert" data-color="error"><svg"#),
    "got: \(error)")
  #expect(
    warning.hasPrefix(#"<div class="cui-console-banner" role="status" data-color="warning"><svg"#),
    "got: \(warning)")
  #expect(error.contains(#"class="cui-console-banner-icon""#), "got: \(error)")
  #expect(
    warning.contains(Lucide.triangleAlert(class: ["cui-console-banner-icon"]).render().html),
    "got: \(warning)")
}

@Test func aCheckboxIsACheckboxBesideAHiddenBox() {
  let got = P(children: [ConsoleCheckbox(label: "Mute", name: "mute")]).render().html
  #expect(
    got.hasPrefix(
      #"<p><label class="cui-console-checkbox"><input name="mute" type="checkbox" class="cui-console-checkbox-input"><span class="cui-console-checkbox-box" aria-hidden="true"><svg"#
    ), "got: \(got)")
}

@Test func aCheckboxWhoseWordsStandElsewhereIsNamedByItsAriaLabelBesideNoWords() {
  let got = P(children: [ConsoleCheckbox(ariaLabel: "Select SIGABRT", name: "issue")]).render().html
  #expect(
    got.hasPrefix(
      #"<p><label class="cui-console-checkbox"><input name="issue" type="checkbox" class="cui-console-checkbox-input" aria-label="Select SIGABRT"><span class="cui-console-checkbox-box" aria-hidden="true"><svg"#
    ), "got: \(got)")
  #expect(got.hasSuffix("</svg></span></label></p>"), "got: \(got)")
}

@Test func aCheckboxWhoseWordsStandElsewhereWritesWhatElseThePageGivesIt() {
  let box = ConsoleCheckbox(
    ariaLabel: "Select SIGABRT", name: "issue", disabled: true, required: true, id: "sigabrt",
    class: ["page-class"], hx: Hx(request: .post("/select")))
  let got = P(children: [box]).render().html
  #expect(
    got.contains(
      #"<input disabled name="issue" required type="checkbox" id="sigabrt" class="cui-console-checkbox-input page-class" aria-label="Select SIGABRT" hx-post="/select">"#
    ), "got: \(got)")
}

@Test func anErrorConsoleMessageIsAnAlert() {
  #expect(
    ConsoleMessage(content: .line(["Failed."]), isError: true).render().html
      == #"<p class="cui-console-message" role="alert" data-state="error">Failed.</p>"#)
}

@Test func aDisclosureAndAnEmptyStateWriteTheirParts() {
  let disclosure = ConsoleDisclosure(title: "More", children: []).render().html
  #expect(
    disclosure.hasPrefix(
      #"<details class="cui-console-disclosure"><summary class="cui-console-disclosure-summary"><svg"#
    ), "got: \(disclosure)")
  let large = ConsoleEmptyState(size: .large, title: "No jobs").render().html
  let small = ConsoleEmptyState(size: .small, title: "No jobs", detail: "Add one.").render().html
  #expect(
    large.hasPrefix(#"<div class="cui-console-empty-state" data-size="lg"><svg"#), "got: \(large)")
  #expect(large.contains(#"class="cui-console-empty-state-icon""#), "got: \(large)")
  #expect(
    small
      == #"<div class="cui-console-empty-state" data-size="sm"><p class="cui-console-empty-state-title">No jobs</p><p class="cui-console-empty-state-detail">Add one.</p></div>"#,
    "got: \(small)")
}

@Test func aCardOfActionsAloneHeadsItAndAListRowWritesItsDetail() {
  let card = ConsoleCard(actions: [ConsoleButton(label: "Edit", action: .button())]).render().html
  #expect(
    card
      == #"<div class="cui-console-card"><div class="cui-console-card-header"><button type="button" class="cui-console-button">Edit</button></div></div>"#,
    "got: \(card)")
  #expect(
    ConsoleList(rows: [ConsoleList.Row(title: "A", detail: "b")]).render().html
      == #"<div class="cui-console-list"><div class="cui-console-list-row"><span class="cui-console-list-title">A</span><span class="cui-console-list-detail">b</span></div></div>"#
  )
}

@Test func aSectionAndADescriptionListWriteTheirClasses() {
  let section = ConsoleSection(title: "Jobs", children: []).render().html
  #expect(section.hasPrefix(#"<section class="cui-console-section">"#), "got: \(section)")
  let dl = ConsoleDescriptionList(items: [ConsoleDescriptionList.Item(term: "A", details: ["b"])])
    .render().html
  #expect(
    dl == #"<dl class="cui-console-description-list"><dt>A</dt><dd>b</dd></dl>"#, "got: \(dl)")
}

private func owner(of axis: ConsoleChart.Axis) -> ConsoleChart {
  ConsoleChart(ariaLabel: "Events", axis: axis, bars: [ConsoleChart.Bar(title: "Mon: 1", value: 1)])
}

@Test func anArtworkIsItsPictureOrTheWordsInItsPlace() {
  let picture = ConsoleArtwork(
    src: "/harbor.jpg", alt: .text("The harbor"), loading: .lazy, id: "harbor", class: ["mb-2"])
  #expect(
    picture.render().html
      == #"<img alt="The harbor" src="/harbor.jpg" loading="lazy" id="harbor" class="cui-console-artwork mb-2">"#,
    "got: \(picture.render().html)")
  let placeholder = ConsoleArtwork(placeholder: "Not uploaded yet")
  #expect(
    placeholder.render().html == #"<span class="cui-console-artwork">Not uploaded yet</span>"#,
    "got: \(placeholder.render().html)")
}

@Test func aSwitchIsACheckboxOfTheSwitchRoleBeforeItsTrack() {
  let got = ConsoleSwitch(
    label: "Alerts", name: "alerts", checked: true, hx: Hx(request: .post("/alerts"))
  )
  .render().html
  #expect(
    got
      == #"<label class="cui-console-switch"><input checked name="alerts" type="checkbox" class="cui-console-switch-input" role="switch" hx-post="/alerts"><span class="cui-console-switch-track" aria-hidden="true"></span>Alerts</label>"#,
    "got: \(got)")
}

@Test func aSwitchWhoseWordsStandElsewhereIsNamedByItsAriaLabel() {
  let got = ConsoleSwitch(ariaLabel: "Alerts for Shop", name: "alerts").render().html
  #expect(got.contains(#"role="switch" aria-label="Alerts for Shop""#), "got: \(got)")
  #expect(got.hasSuffix("</span></label>"), "got: \(got)")
}

@Test func aPopoverIsOpenedByTheButtonThatNamesItWithNoScript() {
  let part = Div(children: [
    ConsoleButton(label: "Pause Until…", action: .command(.togglePopover, for: "pause")),
    ConsolePopover(id: "pause", children: [P(children: ["Until when?"])]),
  ])
  let got = part.render().html
  #expect(
    got
      == #"<div><button command="toggle-popover" commandfor="pause" type="button" class="cui-console-button">Pause Until…</button><div id="pause" class="cui-console-popover" popover="auto"><p>Until when?</p></div></div>"#,
    "got: \(got)")
  #expect(part.check().isEmpty, "\(part.check())")
}

/// A player's control names, in English, for the tests that write a player.
let playerLabels = ConsolePlayer.Labels(
  play: "Play", pause: "Pause", scrubber: "Position", fullScreen: "Full screen",
  exitFullScreen: "Exit full screen")

/// Decision 138.
@Test func aPlayerIsItsVideoItsControlsAndTheTagOfItsScript() throws {
  let player = ConsolePlayer(
    id: "film", title: "The boat", src: "/boat.mp4", poster: "/boat.jpg", labels: playerLabels)
  let got = player.render().html
  let path = try #require(ConsolePlayerScript.servedFiles.first?.path)
  for want in [
    #"<div id="film" class="cui-console-player" role="group" aria-labelledby="film-title"><video poster="/boat.jpg" preload="metadata" playsinline class="cui-console-player-video" tabindex="-1" src="/boat.mp4"></video>"#,
    #"<p id="film-title" class="cui-console-player-title">The boat</p>"#,
    #"<span class="cui-console-player-words cui-console-player-paused">Play</span><span class="cui-console-player-words cui-console-player-playing">Pause</span></button>"#,
    #"type="range" value="0" class="cui-console-player-scrubber" aria-label="Position" aria-valuetext="0:00">"#,
  ] {
    #expect(got.contains(want), "wanted \(want) in: \(got)")
  }
  #expect(
    got.hasSuffix(#"</div><script src="\#(path)" type="module"></script></div>"#), "got: \(got)")
  #expect(!got.contains("popover"), "no captions, and so no menu of them, got: \(got)")
  #expect(player.check().isEmpty, "\(player.check())")
}

@Test func aPlayersCaptionsAreTracksOfTheVideoAndItemsOfItsMenu() {
  let player = ConsolePlayer(
    id: "film", ariaLabel: "The boat", src: "/boat.mp4", labels: playerLabels,
    captions: ConsolePlayer.Captions(
      ariaLabel: "Captions", off: "Off",
      track: ConsolePlayer.Track(label: "English", srclang: "en", src: "/en.vtt"),
      otherTracks: [ConsolePlayer.Track(label: "Deutsch", srclang: "de", src: "/de.vtt")],
      shown: 1))
  let got = player.render().html
  for want in [
    #"<div id="film" class="cui-console-player" role="group" aria-label="The boat">"#,
    #"<track label="English" src="/en.vtt" srclang="en"><track label="Deutsch" src="/de.vtt" srclang="de"></video>"#,
    #"<button popovertarget="film-captions" type="button" class="cui-console-player-button" aria-label="Captions">"#,
    #"<div id="film-captions" class="cui-console-popover" popover="auto">"#,
    #"aria-pressed="false" data-player-track="">"#, #"aria-pressed="false" data-player-track="0">"#,
    #"aria-pressed="true" data-player-track="1">"#,
    #"<span class="cui-console-menu-label"><span lang="de">Deutsch</span></span>"#,
  ] {
    #expect(got.contains(want), "wanted \(want) in: \(got)")
  }
  #expect(player.check().isEmpty, "\(player.check())")
}

@Test func aMenusColumnIsAGroupNamedByItsTitle() {
  let menu = ConsoleMenu(
    id: "display",
    column: ConsoleMenu.Column(
      title: "Order", item: ConsoleMenu.Item(label: "Newest", action: .link("/newest"))),
    otherColumns: [
      ConsoleMenu.Column(item: ConsoleMenu.Item(label: "Oldest", action: .link("/oldest")))
    ])
  let got = menu.render().html
  #expect(
    got
      == #"<div id="display" class="cui-console-popover" popover="auto"><div class="cui-console-menu-columns"><div class="cui-console-menu" role="group" aria-labelledby="display-title-1"><p id="display-title-1" class="cui-console-menu-title">Order</p><a href="/newest" class="cui-console-menu-item"><span class="cui-console-menu-label">Newest</span></a></div><div class="cui-console-menu"><a href="/oldest" class="cui-console-menu-item"><span class="cui-console-menu-label">Oldest</span></a></div></div></div>"#,
    "got: \(got)")
  #expect(menu.check().isEmpty, "\(menu.check())")
}

/// The markup of a menu's one item.
private func menuItem(_ item: ConsoleMenu.Item) throws -> String {
  let html = ConsoleMenu(id: "menu", column: ConsoleMenu.Column(item: item)).render().html
  let before =
    #"<div id="menu" class="cui-console-popover" popover="auto"><div class="cui-console-menu-columns"><div class="cui-console-menu">"#
  let after = "</div></div></div>"
  try #require(html.hasPrefix(before), "got: \(html)")
  try #require(html.hasSuffix(after), "got: \(html)")
  return String(html.dropFirst(before.count).dropLast(after.count))
}

@Test func aMenusCheckedItemSaysSoAndKeepsRoomForItsMarkWhereItIsNot() throws {
  let on = try menuItem(ConsoleMenu.Item(label: "Compact", action: .button(), checked: true))
  #expect(
    on.hasPrefix(
      #"<button popovertarget="menu" popovertargetaction="hide" type="button" class="cui-console-menu-item" aria-pressed="true"><svg"#
    ), "got: \(on)")
  let off = try menuItem(ConsoleMenu.Item(label: "Compact", action: .button(), checked: false))
  #expect(off.contains(#"aria-pressed="false"><svg"#), "got: \(off)")
  let link = try menuItem(ConsoleMenu.Item(label: "Newest", action: .link("/n"), checked: true))
  #expect(
    link.hasPrefix(#"<a href="/n" class="cui-console-menu-item" aria-current="true"><svg"#),
    "got: \(link)")
  let other = try menuItem(ConsoleMenu.Item(label: "Oldest", action: .link("/o"), checked: false))
  #expect(other.hasPrefix(#"<a href="/o" class="cui-console-menu-item"><svg"#), "got: \(other)")
}

@Test func aMenusClosedItemTakesTheFocusDoesNothingAndSaysWhy() throws {
  let got = try menuItem(
    ConsoleMenu.Item(label: "Delete", action: .closed(because: "A run is under way.")))
  #expect(
    got
      == #"<button type="button" class="cui-console-menu-item" aria-disabled="true"><span class="cui-console-menu-label">Delete<span class="cui-console-menu-reason">A run is under way.</span></span></button>"#,
    "got: \(got)")
}

@Test func aMenusItemOpensADialogAndSaysItsLanguage() throws {
  let got = try menuItem(
    ConsoleMenu.Item(
      label: "Löschen…", action: .command(.showModal, for: "delete"), lang: "de", id: "ask",
      scriptData: [ConsoleMenu.Item.ScriptData(name: "row", value: "12")]))
  #expect(
    got
      == #"<button command="show-modal" commandfor="delete" type="button" id="ask" class="cui-console-menu-item" data-row="12"><span class="cui-console-menu-label"><span lang="de">Löschen…</span></span></button>"#,
    "got: \(got)")
}

/// `lang:` is the label's alone: a closed item's reason is in the page's language, so the label's language is not
/// written around it, for a reader's voice and a `:lang()` rule.
@Test func aMenusClosedItemSaysItsLabelsLanguageOnTheLabelAlone() throws {
  let got = try menuItem(
    ConsoleMenu.Item(label: "Löschen", action: .closed(because: "A run is under way."), lang: "de"))
  #expect(
    got
      == #"<button type="button" class="cui-console-menu-item" aria-disabled="true"><span class="cui-console-menu-label"><span lang="de">Löschen</span><span class="cui-console-menu-reason">A run is under way.</span></span></button>"#,
    "got: \(got)")
}

@Test func aPlayButtonOfAnAriaLabelIsItsMarkAloneAndOneOfWordsHoldsBoth() {
  let mark = ConsolePlayButton(
    ariaLabel: "Play the opening",
    scriptData: [ConsolePlayButton.ScriptData(name: "clip", value: "7")])
  let gotMark = mark.render().html
  #expect(
    gotMark.contains(
      #"aria-label="Play the opening" data-size="lg" data-clip="7"><span class="cui-console-play-button-glyph" aria-hidden="true"><svg"#
    ),
    "got: \(gotMark)")
  #expect(gotMark.hasSuffix("</svg></span></button>"), "got: \(gotMark)")
  let words = ConsolePlayButton(paused: "Play", playing: "Stop")
  let gotWords = words.render().html
  #expect(gotWords.contains(#" data-size="sm">"#), "got: \(gotWords)")
  #expect(
    gotWords.hasSuffix(
      #"</span><span class="cui-console-play-button-paused">Play</span><span class="cui-console-play-button-playing">Stop</span></button>"#
    ),
    "got: \(gotWords)")
  #expect(mark.check().isEmpty, "\(mark.check())")
  #expect(words.check().isEmpty, "\(words.check())")
}

@Test func aStripsCellIsALinkOfItsPictureItsWordsAndItsMark() {
  let strip = ConsoleStrip(
    ariaLabel: "Shots",
    group: ConsoleStrip.Group(
      title: "Scene 1",
      cell: ConsoleStrip.Cell(
        label: "1-1", href: "/1-1",
        picture: ConsoleStrip.Picture(src: "/1-1.jpg", alt: .decorative, crop: .leading),
        detail: "4 s", tip: "A boat leaves.", mark: .waiting("Waiting for you"), unused: true),
      otherCells: [ConsoleStrip.Cell(label: "1-2", href: "/1-2")]),
    current: "/1-2", size: .small)
  let got = strip.render().html
  #expect(
    got
      == #"<nav class="cui-console-strip" aria-label="Shots" data-size="sm"><div class="cui-console-strip-group"><p class="cui-console-strip-header"><span class="cui-console-strip-title">Scene 1</span></p><a href="/1-1" class="cui-console-strip-item" data-state="unused"><img alt="" src="/1-1.jpg" loading="lazy" class="cui-console-strip-picture" data-crop="leading"><span class="cui-console-strip-label">1-1</span><span class="cui-console-strip-detail">4 s</span><span class="cui-console-strip-tip">A boat leaves.</span><span class="cui-console-strip-mark" role="img" aria-label="Waiting for you" data-state="waiting"></span></a><a href="/1-2" class="cui-console-strip-item" aria-current="true"><span class="cui-console-strip-picture"></span><span class="cui-console-strip-label">1-2</span></a></div></nav>"#,
    "got: \(got)")
  #expect(strip.check().isEmpty, "\(strip.check())")
}
