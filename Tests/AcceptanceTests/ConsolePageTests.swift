import CiderConsole
import CiderIcons
import Testing
import TypedHTML

private func content(title: Words, wordmark: Words) -> ConsoleContent {
  ConsoleContent(
    sidebar: ConsoleSidebar(
      wordmark: wordmark, home: "/",
      section: ConsoleSidebar.Section(
        item: ConsoleSidebar.Item(label: "Jobs", href: "/jobs", icon: Lucide.clock())),
      ariaLabel: "Console", skipLabel: "Skip to Content", openAriaLabel: "Menu",
      closeAriaLabel: "Close", current: "/jobs"),
    title: title)
}

@Test func aConsolePageWritesTheDocumentAroundItsContent() {
  let page = ConsolePage(
    lang: "en",
    head: [Link(href: "/site.css", rel: "stylesheet")],
    content: ConsoleContent(title: "Jobs"))
  #expect(
    page.document.render().html
      == #"<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><title>Jobs</title><meta name="viewport" content="width=device-width, initial-scale=1"><link href="\#(ConsoleStylesheet.path)" rel="stylesheet"><link href="/site.css" rel="stylesheet"></head><body class="cui-console-page"><div class="cui-console-content"><main id="main" class="cui-console-content-main" tabindex="-1"><header class="cui-console-header"><h1 class="cui-console-h2">Jobs</h1></header></main></div></body></html>"#
  )
  #expect(page.document.check() == [])
}

@Test func aSmallSidebarSaysItsSizeOnItsNavigationAlone() {
  func html(_ size: ConsoleSidebar.Size?) -> String {
    ConsoleContent(
      sidebar: ConsoleSidebar(
        wordmark: "Acme", home: "/",
        section: ConsoleSidebar.Section(item: ConsoleSidebar.Item(label: "Jobs", href: "/jobs")),
        ariaLabel: "Console", skipLabel: "Skip to Content", openAriaLabel: "Menu",
        closeAriaLabel: "Close", size: size),
      title: "Jobs"
    ).render().html
  }
  let small = html(.small)
  #expect(
    small.contains(
      #"<nav id="cui-console-sidebar" class="cui-console-sidebar" popover="auto" aria-label="Console" data-size="sm">"#
    ), "\(small)")
  #expect(small.replacing(#" data-size="sm""#, with: "") == html(nil))
}

@Test func aCanvasHoldsTheBackLinkTheTabsTheTitleAndTheActionsInOneBarOverItsMain() {
  let page = ConsolePage(
    lang: "en",
    content: ConsoleCanvas(
      back: ConsoleContent.Back(label: "Jobs", href: "/jobs"), title: "Backup",
      tabs: ConsoleTabs(
        ariaLabel: "Backup", tab: ConsoleTabs.Tab(label: "Runs", href: "/runs"), current: "/runs"),
      actions: [ConsoleButton(label: "Run", action: .button())],
      children: [P(children: ["Laid out by the page."])]))
  let html = page.document.render().html
  let chevron = Lucide.chevronLeft().render().html
  let button = ConsoleButton(label: "Run", action: .button()).render().html
  #expect(html.contains("<title>Backup</title>"))
  #expect(
    html.contains(
      #"<body class="cui-console-page"><header class="cui-console-canvas-bar"><a href="/jobs" class="cui-console-link cui-console-link-back">\#(chevron)Jobs</a><nav class="cui-console-tabs" aria-label="Backup"><a href="/runs" class="cui-console-tab" aria-current="page">Runs</a></nav><h1 class="cui-console-h6-emph">Backup</h1><div class="cui-console-canvas-actions">\#(button)</div></header><main id="main" tabindex="-1"><p>Laid out by the page.</p></main></body>"#
    ), "\(html)")
  #expect(page.document.check() == [])
}

@Test func aCanvasOfATitleAloneWritesNoEmptyActions() {
  let html = ConsoleCanvas(title: "Backup").render().html
  #expect(
    html
      == #"<header class="cui-console-canvas-bar"><h1 class="cui-console-h6-emph">Backup</h1></header><main id="main" tabindex="-1"></main>"#
  )
}

@Test func aConsolePagesTitleNamesTheSiteAfterThePage() {
  let jobs = ConsolePage(
    lang: "en", content: content(title: "Jobs", wordmark: "Acme"))
  let home = ConsolePage(
    lang: "en", content: content(title: "Acme", wordmark: "Acme"))
  #expect(jobs.document.render().html.contains("<title>Jobs - Acme</title>"))
  #expect(home.document.render().html.contains("<title>Acme</title>"))
}

@Test func aRefusalInsideAConsolePartNamesTheSitesLine() {
  let line = #line + 1
  let back = ConsoleContent.Back(label: "Jobs", href: "#nowhere")
  let content = ConsoleContent(back: back, title: "Job")
  let page = Document(lang: "en", head: Head(title: "x"), body: Body(children: [content]))
  let refusals = page.check()
  #expect(
    refusals.map(\.description) == [
      "AcceptanceTests/ConsolePageTests.swift:\(line): body > div > main > header > a: href names an id no element has: give the element it means the id it names, percent-decoded, or link elsewhere"
    ])
  #expect(refusals.map(\.value) == ["#nowhere"])
}
