import CiderConsole
import Foundation
import Testing
import TypedHTML

/// Decision 135.
@Test func aPageWithTheConfirmDialogWritesItAndLoadsTheKitsScript() throws {
  let html = ConsolePage(
    lang: "en", content: ConsoleContent(title: "Jobs"),
    confirmDialog: ConsoleConfirmDialog(cancel: "Cancel")
  ).document.render().html
  let path = try #require(ConsoleConfirmScript.servedFiles.first?.path)
  #expect(
    html.contains(#"<script src="\#(path)" defer></script></head>"#), "got: \(html)")
  #expect(
    html.contains(
      #"<dialog id="cui-console-confirm" class="cui-console-dialog" aria-describedby="cui-console-confirm-body" aria-labelledby="cui-console-confirm-title" data-confirm-dialog=""><h2 id="cui-console-confirm-title" class="cui-console-dialog-title"></h2><div id="cui-console-confirm-body"><p></p></div><form method="dialog" class="cui-console-dialog-actions"><button type="submit" value="cancel" class="cui-console-button">Cancel</button><button type="submit" value="ok" class="cui-console-button" hidden data-variant="filled"></button></form></dialog></body>"#
    ), "got: \(html)")
}

/// Decision 135.
@Test func aPageWithoutTheConfirmDialogLoadsNoScript() {
  let html = ConsolePage(lang: "en", content: ConsoleContent(title: "Jobs")).document.render().html
  #expect(!html.contains("<script"), "got: \(html)")
  #expect(!html.contains("<dialog"), "got: \(html)")
}
