// decision 138: the kit's player script, on a sound of its own making, as a video's file would need a codec
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { type Browser, expect, type Locator, type Page, test } from "@playwright/test";
import { readShipped, sweepDocument } from "../harness/document.ts";
import { readExamples, root } from "../harness/parts.ts";

const origin = "http://ciderui.test";
const example = readExamples().find(({ part, id }) => part === "console-player" && id === "player");
if (example === undefined) {
  throw new Error("no console-player example player: swift run examples writes it (ConsoleExamples.swift)");
}
const markup = example.markup;

// 2:05 of silence, 8 kHz of one byte
function silence(seconds: number): Buffer {
  const rate = 8000;
  const header = Buffer.alloc(44);
  header.write("RIFF", 0);
  header.writeUInt32LE(36 + seconds * rate, 4);
  header.write("WAVEfmt ", 8);
  header.writeUInt32LE(16, 16);
  header.writeUInt16LE(1, 20);
  header.writeUInt16LE(1, 22);
  header.writeUInt32LE(rate, 24);
  header.writeUInt32LE(rate, 28);
  header.writeUInt16LE(1, 32);
  header.writeUInt16LE(8, 34);
  header.write("data", 36);
  header.writeUInt32LE(seconds * rate, 40);
  return Buffer.concat([header, Buffer.alloc(seconds * rate, 128)]);
}

const film = silence(125);
const script = `<script src="/console-player.js" type="module"></script>`;
const files: Readonly<Record<string, readonly [type: string, body: string]>> = {
  "/": ["text/html", sweepDocument(readShipped("console"), `${markup}${script}`)],
  "/swapped": ["text/html", sweepDocument(readShipped("console"), `<div id="later"></div>${script}`)],
  "/console-player.js": ["text/javascript", readFileSync(join(root, "dist", "console-player.js"), "utf8")],
  "/boat.en.vtt": ["text/vtt", "WEBVTT\n\n00:00.000 --> 01:00.000\nCast <i>off</i>\n\n01:00.000 --> 02:00.000\nLand\n"],
  "/boat.de.vtt": ["text/vtt", "WEBVTT\n\n00:00.000 --> 02:00.000\nLeinen los\n"],
};

interface Opened {
  readonly page: Page;
  readonly player: Locator;
  readonly video: Locator;
}

async function open(browser: Browser, at = "/", { touch = false, fakeClock = false } = {}): Promise<Opened> {
  const context = await browser.newContext({ viewport: { width: 1200, height: 800 }, hasTouch: touch });
  await context.route(`${origin}/**`, async (route) => {
    const path = new URL(route.request().url()).pathname;
    if (path === "/boat.mp4") {
      const range = /^bytes=(\d+)-(\d*)$/.exec(route.request().headers()["range"] ?? "");
      if (range === null) {
        await route.fulfill({
          status: 200,
          contentType: "audio/wav",
          headers: { "Accept-Ranges": "bytes" },
          body: film,
        });
        return;
      }
      const [, first = "", end = ""] = range;
      const from = Number(first);
      const to = end === "" ? film.length - 1 : Number(end);
      await route.fulfill({
        status: 206,
        contentType: "audio/wav",
        headers: {
          "Accept-Ranges": "bytes",
          "Content-Range": `bytes ${String(from)}-${String(to)}/${String(film.length)}`,
        },
        body: film.subarray(from, to + 1),
      });
      return;
    }
    const file = files[path];
    if (file === undefined) {
      await route.fulfill({ status: 404, body: "" });
      return;
    }
    await route.fulfill({ status: 200, contentType: file[0], body: file[1] });
  });
  const page = await context.newPage();
  if (fakeClock) {
    await page.clock.install({ time: 0 });
  }
  await page.goto(`${origin}${at}`);
  if (fakeClock) {
    // an installed clock runs on beside the real one: paused, it moves by runFor alone, so a still's end is exact
    await page.clock.pauseAt(3_600_000);
  }
  return { page, player: page.locator(".cui-console-player"), video: page.locator("video") };
}

const paused = async (video: Locator): Promise<boolean> => video.evaluate((it: HTMLVideoElement) => it.paused);
const ready = async (player: Locator): Promise<void> =>
  expect(player.locator("[data-player-part=remaining]")).toHaveText("-2:05");
// away from the button in the middle
const picture = { position: { x: 200, y: 300 } };

test("the player's button and its picture play and pause the video, and the button is named by what it does", async ({
  browser,
}) => {
  const { page, player, video } = await open(browser);
  await ready(player);
  await player.getByRole("button", { name: "Play", exact: true }).click();
  await expect(player).toHaveAttribute("data-state", "playing");
  expect(await paused(video)).toBe(false);
  await player.getByRole("button", { name: "Pause", exact: true }).click();
  await expect(player).not.toHaveAttribute("data-state");
  expect(await paused(video)).toBe(true);
  await player.locator(".cui-console-player-overlay").click(picture);
  await expect(player).toHaveAttribute("data-state", "playing");
  await page.context().close();
});

test("the player's scrubber moves in the video, and the times and the fill say where it is", async ({ browser }) => {
  const { page, player, video } = await open(browser);
  await ready(player);
  const scrubber = player.getByRole("slider", { name: "Position" });
  await expect(scrubber).toHaveAttribute("aria-valuetext", "0:00");
  await scrubber.fill("65");
  await expect.poll(async () => video.evaluate((it: HTMLVideoElement) => it.currentTime)).toBe(65);
  await expect(scrubber).toHaveAttribute("aria-valuetext", "1:05");
  await expect(player.locator("[data-player-part=elapsed]")).toHaveText("1:05");
  await expect(player.locator("[data-player-part=remaining]")).toHaveText("-1:00");
  expect(await scrubber.evaluate((it) => it.style.getPropertyValue("--cui-console-player-value"))).toBe("52%");
  await page.context().close();
});

test("the player draws the captions its menu has chosen, in their language, and none where it is off", async ({
  browser,
}) => {
  const { page, player } = await open(browser);
  await ready(player);
  const cue = player.locator(".cui-console-player-cue");
  const choose = async (name: string): Promise<void> => {
    await player.getByRole("button", { name: "Captions" }).click();
    await player.getByRole("button", { name, exact: true }).click();
    await expect(player.locator(".cui-console-popover"), "a choice closes the menu").toBeHidden();
  };
  await player.getByRole("slider").fill("5");
  await expect(cue).toHaveText("Cast off");
  await expect(cue.locator("i"), "a cue's own markup is kept").toHaveText("off");
  await expect(cue).toHaveAttribute("lang", "en");
  await choose("Deutsch");
  await expect(cue).toHaveText("Leinen los");
  await expect(cue).toHaveAttribute("lang", "de");
  await choose("English");
  await player.getByRole("slider").fill("65");
  await expect(cue).toHaveText("Land");
  await choose("Off");
  await expect(cue).toHaveText("");
  await player.getByRole("button", { name: "Captions" }).click();
  await expect(player.getByRole("button", { name: "Off", exact: true })).toHaveAttribute("aria-pressed", "true");
  await expect(player.getByRole("button", { name: "English", exact: true })).toHaveAttribute("aria-pressed", "false");
  await page.context().close();
});

// what the script finds the player's controls by, written where no control of the player's is: on the player itself, and
// on what it stands in
for (const [name, value] of [
  ["data-player-part", "full-screen"],
  ["data-player-track", "0"],
  ["class", "cui-console-player-play"],
] as const) {
  for (const outside of ["body", ".cui-console-player"]) {
    test(`a press in the player is its control's own where ${outside} has ${name} "${value}"`, async ({ browser }) => {
      const { page, player } = await open(browser);
      await ready(player);
      await page.locator(outside).evaluate(
        (it, [attribute, written]) => {
          it.setAttribute(attribute, `${it.getAttribute(attribute) ?? ""} ${written}`.trim());
        },
        [name, value] as const,
      );
      const english = player.getByRole("button", { name: "English", exact: true });
      const deutsch = player.getByRole("button", { name: "Deutsch", exact: true });
      await player.getByRole("button", { name: "Captions" }).click();
      await expect(english, "opening the menu chooses nothing").toHaveAttribute("aria-pressed", "true");
      await expect(player, "nor does it play").not.toHaveAttribute("data-state");
      await deutsch.click();
      await expect(player.locator(".cui-console-popover"), "a choice closes the menu").toBeHidden();
      await player.getByRole("button", { name: "Captions" }).click();
      await expect(deutsch).toHaveAttribute("aria-pressed", "true");
      await expect(english).toHaveAttribute("aria-pressed", "false");
      await expect(player).not.toHaveAttribute("data-state");
      expect(await page.evaluate(() => document.fullscreenElement === null), "nothing fills the screen").toBe(true);
      await page.context().close();
    });
  }
}

test("the player's controls hide under a still pointer while it plays, and a move or a pause shows them", async ({
  browser,
}) => {
  const { page, player } = await open(browser, "/", { fakeClock: true });
  await ready(player);
  await page.clock.runFor(10_000);
  await expect(player, "nothing hides while it is paused").not.toHaveAttribute("data-controls");
  const picturePress = player.locator(".cui-console-player-overlay");
  await picturePress.click(picture);
  await expect(player).toHaveAttribute("data-state", "playing");
  await expect(player).not.toHaveAttribute("data-controls");
  await page.clock.runFor(3000);
  await expect(player).toHaveAttribute("data-controls", "hidden");
  const bar = player.locator(".cui-console-player-bar");
  const button = player.locator(".cui-console-player-play");
  for (const gone of [bar, button]) {
    await expect(gone).toHaveCSS("opacity", "0");
    await expect(gone, "a press there is the picture's").toHaveCSS("pointer-events", "none");
  }
  await expect(player.locator(".cui-console-player-title")).toHaveCSS("opacity", "0");
  await expect(picturePress).toHaveCSS("cursor", "none");
  await expect
    .poll(async () => picturePress.evaluate((it) => getComputedStyle(it, "::before").opacity), {
      message: "the picture whole, with nothing darkened",
    })
    .toBe("0");
  await page.mouse.move(300, 300);
  await expect(player).not.toHaveAttribute("data-controls");
  await page.clock.runFor(3000);
  await expect(player).toHaveAttribute("data-controls", "hidden");
  await picturePress.click(picture);
  await expect(player).not.toHaveAttribute("data-state");
  await page.clock.runFor(10_000);
  await expect(player).not.toHaveAttribute("data-controls");
  await page.context().close();
});

test("the player's controls stay in sight of who is at one by the keyboard, while it plays", async ({ browser }) => {
  const { page, player } = await open(browser, "/", { fakeClock: true });
  await ready(player);
  await page.keyboard.press("Tab");
  await expect(player.getByRole("button", { name: "Play", exact: true }), "the video is no stop").toBeFocused();
  await page.keyboard.press("Enter");
  await expect(player).toHaveAttribute("data-state", "playing");
  await page.clock.runFor(3000);
  await expect(player).toHaveAttribute("data-controls", "hidden");
  await expect(player.locator(".cui-console-player-bar")).toHaveCSS("opacity", "1");
  await expect(player.locator(".cui-console-player-play")).toHaveCSS("opacity", "1");
  await page.context().close();
});

// A browser fires play and pause after it has moved the video, and another of its events may come first and draw the new
// state, or after the still has ended: the still is to start and end as the state is drawn, from whichever event, and a
// play or a pause that comes late is to change nothing. The browser's own play and pause are caught at the window, which a
// capture listener hears before the document's, and are let no further: each is waited for, so what the test sends meets
// the script alone, and no event of the browser's stands between two steps
test("the player's still starts and ends as its state is drawn, whichever event drew it, and a late play or pause changes nothing", async ({
  browser,
}) => {
  const { page, player, video } = await open(browser, "/", { fakeClock: true });
  await ready(player);
  const html = page.locator("html");
  const caught = async (type: "play" | "pause"): Promise<void> => {
    await page.evaluate((own) => {
      window.addEventListener(
        own,
        (event) => {
          event.stopPropagation();
          document.documentElement.setAttribute(`data-${own}-caught`, "");
        },
        { capture: true, once: true },
      );
    }, type);
  };
  const send = async (type: "play" | "pause" | "timeupdate"): Promise<void> => {
    await video.evaluate((it: HTMLVideoElement, own) => {
      it.dispatchEvent(new Event(own));
    }, type);
  };
  await caught("play");
  await player.getByRole("button", { name: "Play", exact: true }).click();
  await expect(html).toHaveAttribute("data-play-caught");
  await send("timeupdate");
  await expect(player, "a media event before the play draws the state").toHaveAttribute("data-state", "playing");
  await page.clock.runFor(3000);
  await expect(player, "and starts the still, which ends").toHaveAttribute("data-controls", "hidden");
  await send("play");
  await expect(player, "a play that comes late shows the controls not").toHaveAttribute("data-controls", "hidden");
  await caught("pause");
  await video.evaluate((it: HTMLVideoElement) => {
    it.pause();
  });
  await expect(html).toHaveAttribute("data-pause-caught");
  await send("timeupdate");
  await expect(player, "a media event before the pause draws the state").not.toHaveAttribute("data-state");
  await expect(player, "and ends the still, showing the controls").not.toHaveAttribute("data-controls");
  await send("pause");
  await expect(player, "a pause that comes late changes nothing").not.toHaveAttribute("data-controls");
  await page.context().close();
});

test("the player's full-screen button fills the screen with the player and gives it back", async ({ browser }) => {
  const { page, player } = await open(browser);
  await ready(player);
  const isWhole = async (): Promise<boolean> => player.evaluate((it) => document.fullscreenElement === it);
  await player.getByRole("button", { name: "Full screen", exact: true }).click();
  await expect.poll(isWhole).toBe(true);
  await player.getByRole("button", { name: "Exit full screen", exact: true }).click();
  await expect.poll(isWhole).toBe(false);
  await expect(player.getByRole("button", { name: "Full screen", exact: true })).toBeVisible();
  await page.context().close();
});

test("a finger on the player's picture hides and shows its controls, and does not pause it", async ({ browser }) => {
  const { page, player, video } = await open(browser, "/", { touch: true });
  await ready(player);
  await player.getByRole("button", { name: "Play", exact: true }).tap();
  await expect(player).toHaveAttribute("data-state", "playing");
  const overlay = player.locator(".cui-console-player-overlay");
  await overlay.tap(picture);
  await expect(player).toHaveAttribute("data-controls", "hidden");
  await overlay.tap(picture);
  await expect(player).not.toHaveAttribute("data-controls");
  await overlay.tap(picture);
  await expect(player).toHaveAttribute("data-controls", "hidden");
  await overlay.tap();
  await expect(player, "in the middle, where the button is hidden, too").not.toHaveAttribute("data-controls");
  expect(await paused(video)).toBe(false);
  await page.context().close();
});

test("a finger's press on a control keeps the controls in sight and starts their still again, while it plays", async ({
  browser,
}) => {
  const { page, player } = await open(browser, "/", { touch: true, fakeClock: true });
  await ready(player);
  await player.getByRole("button", { name: "Play", exact: true }).tap();
  await expect(player).toHaveAttribute("data-state", "playing");
  await page.clock.runFor(2500);
  await player.getByRole("button", { name: "Full screen", exact: true }).tap();
  await page.clock.runFor(500);
  await expect(player, "past the still, as the press began it again").not.toHaveAttribute("data-controls");
  await page.clock.runFor(2500);
  await expect(player, "and the new still ends").toHaveAttribute("data-controls", "hidden");
  await player.locator(".cui-console-player-overlay").tap(picture);
  await expect(player).not.toHaveAttribute("data-controls");
  await page.clock.runFor(2500);
  await player.getByRole("button", { name: "Captions" }).tap();
  await page.clock.runFor(3000);
  await expect(player, "the still ends though the menu is open").toHaveAttribute("data-controls", "hidden");
  await player.getByRole("button", { name: "Deutsch", exact: true }).tap();
  await expect(player.locator(".cui-console-popover"), "a choice closes the menu").toBeHidden();
  await expect(player, "the choice shows the controls").not.toHaveAttribute("data-controls");
  await page.clock.runFor(2500);
  await expect(player, "and begins a whole still").not.toHaveAttribute("data-controls");
  await page.clock.runFor(500);
  await expect(player, "which ends as any does").toHaveAttribute("data-controls", "hidden");
  await page.context().close();
});

test("a player that comes into the page after the script works as one that was there", async ({ browser }) => {
  const { page, player } = await open(browser, "/swapped");
  await page.locator("#later").evaluate((it, html) => {
    it.innerHTML = html;
  }, markup);
  await ready(player);
  await player.getByRole("button", { name: "Play", exact: true }).click();
  await expect(player).toHaveAttribute("data-state", "playing");
  await page.context().close();
});
