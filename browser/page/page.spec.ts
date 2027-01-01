import { type Browser, expect, type Page, test } from "@playwright/test";
import { home } from "../../reference/apple.com/records/home.ts";
import { product } from "../../reference/apple.com/records/product.ts";
import { store } from "../../reference/apple.com/records/store.ts";
import { tracking } from "../../reference/tracking/table.ts";
import { fontStack, readShipped, sweepDocument } from "../harness/document.ts";
import { focus } from "../harness/input.ts";
import { readKitSources } from "../harness/lint.ts";
import { same } from "../harness/normalize.ts";
import { open, openDocument, type PageOptions, playwrightDriver, type Settings } from "../harness/page.ts";
import { framed, readExamples, sets } from "../harness/parts.ts";
import { defaultHeight } from "../harness/plan.ts";
import { sweepSheet } from "../harness/sheets.ts";
import { one, style } from "../harness/sweep.ts";
import { record, type Wanted } from "../harness/want.ts";
import { outline } from "../rules/verdict.ts";

const markup = `<p id="text">Text <strong id="strong">bold</strong> <b id="b">bold</b></p><p id="sans" class="font-sans">sans</p><button id="button">Buy</button>
<section id="dark" class="cui-dark dark:underline"><p id="in-dark" class="dark:underline">in a dark block</p>
  <div id="light" class="cui-light"><p id="in-light" class="dark:underline">light inside dark</p></div></section>
<p id="outside" class="dark:underline">outside</p><p id="moving" style="transition: color 1s 0.5s">moving</p><button id="plain" class="outline-none">Plain</button>
<p id="md" class="md:underline">md</p><p id="lg" class="lg:underline">lg</p><p id="xl" class="xl:underline">xl</p>
<style>@keyframes cui-test { to { opacity: 0.5; } }</style><p id="animated" style="animation: cui-test 1s infinite">animated</p><div id="smooth" style="scroll-behavior: smooth">smooth</div>
<div id="fixed" style="background-attachment: fixed">fixed</div><style>#pseudo::before { content: ""; transition: color 1s 0.5s; animation: cui-test 1s infinite; }</style><p id="pseudo">pseudo</p>`;

const desktop: PageOptions = {
  width: 1200,
  height: defaultHeight,
  touch: false,
  forcedColors: false,
  reducedMotion: false,
};

const recorded = (want: Wanted, prop: string): string => want.at(1200).get(prop)?.value ?? "";

// apple.com's, the records tokens.css's --cui-c-text and --cui-c-bg are held to (browser/tokens/)
const light = {
  color: recorded(record(home, "page.body", ["color"]), "color"),
  "background-color": recorded(record(home, "page.body", ["background-color"]), "background-color"),
};
const dark = {
  color: recorded(record(home, "tile.dark-headline", ["color"]), "color"),
  "background-color": recorded(record(product, "page.body", ["background-color"]), "background-color"),
};

async function kitPage(browser: Browser, options: PageOptions = desktop, settings?: Settings): Promise<Page> {
  return openDocument(browser, sweepDocument(sweepSheet("kit"), markup), options, settings);
}

function wanted(prop: string, want: string, got: string, what: string): void {
  expect(same(prop, got, want), `${what}: ${got} (want ${want})`).toBe(true);
}

test("the body draws apple.com's text in the kit's stack", async ({ browser, browserName }) => {
  const page = await kitPage(browser);
  // Firefox computes no font smoothing (-moz-osx-font-smoothing is macOS's alone): the stylesheet is read below
  const smoothing = browserName === "firefox" ? [] : ["-webkit-font-smoothing"];
  const props = [
    "font-size",
    "line-height",
    "font-weight",
    "color",
    "background-color",
    ...smoothing,
    "font-synthesis",
    "text-rendering",
  ];
  const body = await style(page, "body", [...props, "letter-spacing", "font-family"]);
  const homeBody = record(home, "page.body", props).at(1200);
  for (const prop of props) {
    const want = homeBody.get(prop);
    wanted(prop, want?.value ?? "", body[prop] ?? "", `body ${prop} is ${want?.source ?? ""}`);
  }
  // Firefox's, on macOS: Chromium drops it, so the stylesheet is read
  expect(
    sweepSheet("kit"),
    "body declares no -moz-osx-font-smoothing: grayscale, which apple.com's stylesheets do",
  ).toMatch(/(^|[}\s])body\{[^}]*-moz-osx-font-smoothing:grayscale/);
  expect(
    Math.abs(
      Number.parseFloat(body["letter-spacing"] ?? "") -
        17 * (tracking.find(({ size }) => size === 17)?.em ?? Number.NaN),
    ),
    "body letter-spacing is the 17px value reference/tracking/table.ts fits",
  ).toBeLessThanOrEqual(0.001);
  wanted("font-family", fontStack, body["font-family"] ?? "", "body font-family is the stack");
  wanted("font-family", fontStack, await one(page, "#sans", "font-family"), "font-sans is the stack, not Tailwind's");
  await page.context().close();
});

test("strong and b are apple.com's bold weight", async ({ browser }) => {
  const page = await kitPage(browser);
  const bold = record(store, "page.strong", ["font-weight"]).at(1200).get("font-weight");
  for (const id of ["#strong", "#b"]) {
    expect(await one(page, id, "font-weight"), `${id} is ${bold?.source ?? ""}`).toBe(bold?.value);
  }
  await page.context().close();
});

test("the focus ring is apple.com's on keyboard focus alone, and a utility drops it", async ({ browser }) => {
  const page = await kitPage(browser);
  expect(await one(page, "#button", "outline-style"), "no ring at rest").toBe("none");
  const driver = playwrightDriver(page);
  await focus(driver, "#button");
  expect(await page.evaluate(() => document.activeElement?.matches(":focus-visible")), "Tab draws :focus-visible").toBe(
    true,
  );
  const read = await style(page, "#button", outline);
  const homeFocus = record(home, "button", outline, { state: "focus-visible" }).at(1200);
  for (const prop of outline) {
    const want = homeFocus.get(prop);
    wanted(prop, want?.value ?? "", read[prop] ?? "", `the focus ring's ${prop} is ${want?.source ?? ""}`);
  }
  await focus(driver, "#plain");
  expect(
    await one(page, "#plain", "outline-style"),
    "a utility on the element wins over base.css: outline-none drops the ring",
  ).toBe("none");
  await page.context().close();
});

test("a cui-dark or cui-light block draws its own scheme's text and ground", async ({ browser }) => {
  const page = await kitPage(browser);
  for (const block of [
    { id: "text", what: "text on the page", scheme: light, ground: false },
    { id: "dark", what: "a cui-dark block", scheme: dark, ground: true },
    { id: "in-dark", what: "text in a cui-dark block", scheme: dark, ground: false },
    { id: "light", what: "a cui-light block inside a dark one", scheme: light, ground: true },
    { id: "in-light", what: "text in a cui-light block inside a dark one", scheme: light, ground: false },
  ]) {
    const got = await style(page, `#${block.id}`, ["color", "background-color"]);
    expect(got["color"], `${block.what}: its color`).toBe(block.scheme.color);
    // a paragraph paints no ground of its own: only the blocks do
    if (block.ground) {
      expect(got["background-color"], `${block.what}: its ground`).toBe(block.scheme["background-color"]);
    }
  }
  await page.context().close();
});

test("the dark variant applies in a cui-dark block whatever the system's appearance", async ({ browser }) => {
  const page = await kitPage(browser);
  for (const [id, what, want] of [
    ["dark", "applies to the dark block itself", "underline"],
    ["in-dark", "applies in a dark block", "underline"],
    ["outside", "does not apply outside", "none"],
    ["in-light", "applies in a light block inside a dark one too: for what no token carries", "underline"],
  ] as const) {
    expect(await one(page, `#${id}`, "text-decoration-line"), `dark: ${what}`).toBe(want);
  }
  await page.context().close();
  const inDark = await kitPage(browser, desktop, { systemDark: true, moreContrast: false });
  expect(await one(inDark, "#outside", "text-decoration-line"), "dark: does not follow the OS's appearance").toBe(
    "none",
  );
  await inDark.context().close();
});

test("of a text's and a ground's color names, only its own kind is a utility", () => {
  const css = sweepSheet("kit");
  expect(
    ["bg-alt", "bg-secondary", "bg-error", "text-alt"].filter((utility) => css.includes(`.${utility}{`)),
    "text- and bg- names apart: of bg-alt, bg-secondary, bg-error and text-alt, bg-alt alone a utility",
  ).toEqual(["bg-alt"]);
});

test("the breakpoints are apple.com's three and no other", async ({ browser }) => {
  const breakpoints = [
    ["md", 734, 735],
    ["lg", 1068, 1069],
    ["xl", 1440, 1441],
  ] as const;
  expect(sweepSheet("breakpoints").match(/min-width:[^)]+/g), "the kit's breakpoints alone: no sm: or 2xl:").toEqual(
    breakpoints.map(([, , at]) => `min-width:${String(at)}px`),
  );
  const page = await kitPage(browser);
  for (const [id, below, at] of breakpoints) {
    await page.setViewportSize({ width: below, height: defaultHeight });
    expect(await one(page, `#${id}`, "text-decoration-line"), `${id}: not at ${String(below)}px`).toBe("none");
    await page.setViewportSize({ width: at, height: defaultHeight });
    expect(await one(page, `#${id}`, "text-decoration-line"), `${id}: from ${String(at)}px, apple.com's`).toBe(
      "underline",
    );
  }
  await page.context().close();
});

test("reduced motion stills every transition and ends every animation at once", async ({ browser }) => {
  const moving = await kitPage(browser);
  expect(await one(moving, "#moving", "transition-duration"), "a transition moves without the preference").toBe("1s");
  await moving.context().close();
  const page = await kitPage(browser, { ...desktop, reducedMotion: true });
  for (const [transitioned, animated, pseudo, what] of [
    ["#moving", "#animated", null, "an element"],
    ["#pseudo", "#pseudo", "::before", "a pseudo-element"],
  ] as const) {
    const transition = await style(page, transitioned, ["transition-duration", "transition-delay"], pseudo);
    expect(transition["transition-duration"], `reduced motion stills ${what}'s transition`).toBe("0s");
    expect(transition["transition-delay"], `reduced motion drops ${what}'s transition delay`).toBe("0s");
    const animation = await style(
      page,
      animated,
      ["animation-duration", "animation-delay", "animation-iteration-count"],
      pseudo,
    );
    for (const [prop, want] of [
      ["animation-duration", "0.001s"],
      ["animation-delay", "-0.001s"],
      ["animation-iteration-count", "1"],
    ] as const) {
      expect(animation[prop], `reduced motion ends ${what}'s animation at once, once: ${prop}`).toBe(want);
    }
  }
  expect(await one(page, "#smooth", "scroll-behavior"), "reduced motion scrolls at once").toBe("auto");
  expect(
    await one(page, "#fixed", "background-attachment"),
    "reduced motion scrolls a fixed background with its page",
  ).toBe("scroll");
  await page.context().close();
});

const divider = { site: "--cui-c-divider", console: "--cui-c-console-neutral-border-tertiary" } as const;

const setColors = [
  {
    id: "body",
    classes: "text-body",
    prop: "color",
    token: { site: "--cui-c-text", console: "--cui-c-console-neutral-label-primary" },
  },
  {
    id: "secondary",
    classes: "text-secondary",
    prop: "color",
    token: { site: "--cui-c-text-2", console: "--cui-c-console-neutral-label-secondary" },
  },
  {
    id: "error",
    classes: "text-error",
    prop: "color",
    token: { site: "--cui-c-error", console: "--cui-c-console-error-label-primary" },
  },
  {
    id: "page",
    classes: "bg-page",
    prop: "background-color",
    token: { site: "--cui-c-bg", console: "--cui-c-console-neutral-background-primary" },
  },
  {
    id: "alt",
    classes: "bg-alt",
    prop: "background-color",
    token: { site: "--cui-c-bg-alt", console: "--cui-c-console-card" },
  },
  {
    id: "edge",
    classes: "border border-border",
    prop: "border-top-color",
    token: { site: "--cui-c-border", console: "--cui-c-console-field-border" },
  },
  { id: "bare", classes: "border", prop: "border-top-color", token: divider },
  { id: "top", classes: "border-t", prop: "border-top-color", token: divider },
  { id: "divider", classes: "border border-divider", prop: "border-top-color", token: divider },
  {
    id: "link",
    classes: "text-link",
    prop: "color",
    token: { site: "--cui-c-link", console: "--cui-c-console-brand-label-primary" },
  },
] as const;

// README.md's setup
async function sitePage(
  browser: Browser,
  set: (typeof sets)[number],
  body: string,
  settings?: Settings,
): Promise<Page> {
  const page = await openDocument(
    browser,
    sweepDocument(readShipped(set), body),
    { ...desktop, reducedMotion: true },
    settings,
  );
  await page.addStyleTag({ content: sweepSheet("own") });
  return page;
}

test("a site's own utilities draw the colors of the set its page links", async ({ browser }) => {
  const drawn: Record<string, Record<string, string>> = {};
  for (const set of sets) {
    const body =
      setColors
        .map(
          (c) =>
            `<p id="${c.id}" class="${c.classes}">a</p><p id="${c.id}-want" style="${c.prop}: var(${c.token[set]}); border-style: solid">a</p>`,
        )
        .join("") +
      `<style>#bare-pseudo::before, #bare-pseudo::after { content: ""; display: block; border-top-width: 1px; border-top-style: solid; }</style><p id="bare-pseudo">a</p>`;
    drawn[set] = {};
    // dark on a page of its own, as the console's link and accent share a light side; ConsoleScheme has no dark
    const darkPage = {
      site: { body: `<section class="cui-dark">${body}</section>`, systemDark: false },
      console: { body, systemDark: true },
    }[set];
    for (const scheme of ["light", "dark"] as const) {
      const page =
        scheme === "light"
          ? await sitePage(browser, set, body)
          : await sitePage(browser, set, darkPage.body, { systemDark: darkPage.systemDark, moreContrast: false });
      for (const c of setColors) {
        const got = await one(page, `#${c.id}`, c.prop);
        const want = await one(page, `#${c.id}-want`, c.prop);
        if (scheme === "light") {
          drawn[set][c.id] = got;
        }
        expect(got, `${set}, ${scheme}: a site's own ${c.classes} draws ${c.token[set]}`).toBe(want);
      }
      if (scheme === "dark") {
        expect(await one(page, "#body", "color"), `${set}: the dark page draws its text dark's`).not.toBe(
          drawn[set]["body"],
        );
      }
      const bare = await one(page, "#bare-want", "border-top-color");
      for (const pseudo of ["::before", "::after"]) {
        expect(
          await one(page, "#bare-pseudo", "border-top-color", pseudo),
          `${set}, ${scheme}: a bare border on ${pseudo} draws ${divider[set]} too`,
        ).toBe(bare);
      }
      await page.context().close();
    }
  }
  // a set whose names drew the other set's colors would pass the checks above were the two the same
  for (const [id, what] of [
    ["secondary", "text-secondary"],
    ["bare", "a bare border"],
  ] as const) {
    expect(drawn["site"]?.[id], `the sets draw ${what} apart`).not.toBe(drawn["console"]?.[id]);
  }
});

// the cui- classes that a file's enum writes: from its first line to the first brace that closes at the line's start, as
// swift-format, which the gate holds the kit's sources to, indents every other one, or that line alone where it closes it
function classesOfEnum(swift: string, name: string): string[] {
  const written = new RegExp(String.raw`^(?:\w+ )*enum ${name}\b(?:.*\}$|[^]*?^\})`, "m").exec(swift)?.[0] ?? "";
  return written.match(/cui-[a-z-]+/g) ?? [];
}

test("an enum's classes are read to its own end, whatever braces stand in it, and none past it", () => {
  const after = `enum Other {\n  var \`class\`: Class {\n    "cui-other"\n  }\n}\n`;
  for (const [own, classes] of [
    [
      `public enum Scheme: Sendable {\n  case light\n\n  var isDark: Bool {\n    switch self {\n    case .light: false\n    }\n  }\n\n  var \`class\`: Class {\n    switch self {\n    case .light: "cui-light"\n    }\n  }\n}\n`,
      ["cui-light"],
    ],
    [`enum Scheme: String {\n  case light = "cui-light"\n  case dim = "cui-dim"\n}\n`, ["cui-light", "cui-dim"]],
    [`enum Scheme: String { case light = "cui-light" }\n`, ["cui-light"]],
  ] as const) {
    expect(classesOfEnum(own + after, "Scheme"), own).toEqual(classes);
  }
});

// each class ConsolePage(scheme:) may write on <html>, and none
const consoleSchemes = ["", ...readKitSources().flatMap(({ swift }) => classesOfEnum(swift, "ConsoleScheme"))];

test("a site's own dark: utility applies on a console page that is drawn dark, whatever sets it so, and on no other", async ({
  browser,
}) => {
  expect(consoleSchemes, "the schemes read in Sources/CiderConsole/Kit.swift").toContain("cui-light");
  const words = `<div id="page" class="cui-console-page dark:underline"><p id="text" class="text-body dark:underline">a</p><section class="cui-dark"><p id="marked" class="dark:underline">a</p></section></div>`;
  const read: Record<string, string[]> = {};
  const drawnDark: string[] = [];
  for (const scheme of consoleSchemes) {
    for (const systemDark of [false, true]) {
      const page = await sitePage(browser, "console", words, { systemDark, moreContrast: false });
      await page.evaluate((name) => {
        document.documentElement.className = name;
      }, scheme);
      const at = `${scheme === "" ? "no scheme" : scheme}, the system ${systemDark ? "dark" : "light"}`;
      const lightText = await page.evaluate(() => {
        const probe = document.createElement("p");
        probe.style.cssText = "color-scheme: light; color: var(--cui-c-console-neutral-label-primary)";
        document.body.append(probe);
        return getComputedStyle(probe).color;
      });
      if ((await one(page, "#text", "color")) !== lightText) {
        drawnDark.push(at);
      }
      read[at] = await Promise.all(
        ["#page", "#text", "#marked"].map(async (id) => one(page, id, "text-decoration-line")),
      );
      await page.context().close();
    }
  }
  // the console's sheet has no cui-dark (decision 133), so a block of it is drawn as its page is
  expect(drawnDark, "the console pages drawn dark").toEqual(["no scheme, the system dark"]);
  expect(read, "text-decoration-line of the page, a text and a text in a cui-dark block").toEqual(
    Object.fromEntries(
      Object.keys(read).map((at) => [
        at,
        Array.from({ length: 3 }, () => (drawnDark.includes(at) ? "underline" : "none")),
      ]),
    ),
  );
});

test("under reduced motion a spinner still turns and another animation ends at once", async ({ browser }) => {
  const marks = `<span id="spinner" class="animate-spin">a</span><span id="still" style="animation: spin 1s infinite">a</span>
<style>#mark::before { content: ""; animation: spin 1s infinite; }</style><span id="mark">a</span>`;
  for (const set of sets) {
    const page = await sitePage(browser, set, marks);
    const spinner = await style(page, "#spinner", ["animation-duration", "animation-iteration-count"]);
    expect(
      spinner["animation-duration"],
      `${set}: under reduced motion animate-spin still turns, its own duration`,
    ).toBe("1s");
    expect(
      spinner["animation-iteration-count"],
      `${set}: under reduced motion animate-spin still turns, without end`,
    ).toBe("infinite");
    expect(
      await one(page, "#still", "animation-duration"),
      `${set}: under reduced motion another animation still ends at once`,
    ).toBe("0.001s");
    expect(
      await one(page, "#mark", "animation-duration", "::before"),
      `${set}: under reduced motion a ::before's animation ends at once too`,
    ).toBe("0.001s");
    await page.context().close();
  }
});

test("what a link brings into view on a ConsoleCanvas stands clear of its bar, at every width, under a mouse and a finger", async ({
  browser,
}) => {
  // in a console page's type, which the back link's height is from
  const canvases = readExamples()
    .filter(({ part }) => part === "console-canvas")
    .map((example) => ({ id: example.id, shown: framed(example) }));
  expect(
    canvases.map(({ id }) => id),
    "the canvas's examples",
  ).toEqual(["canvas", "tabs"]);
  const small = ' data-size="sm"';
  const bars = [
    ...canvases.map(({ id, shown }) => ({ what: id, shown })),
    // a button as ConsoleButton writes it where no size is given, taller than the examples' small one
    ...canvases.map(({ id, shown }) => {
      expect(shown, `${id} holds a small button`).toContain(small);
      return { what: `${id} with a medium button`, shown: shown.replace(small, "") };
    }),
  ];
  const tall = `<div style="height: 3000px"></div>`;
  const covered: string[] = [];
  for (const { what, shown } of bars) {
    const example = shown.replace("</main>", `${tall}<h2 id="target">Target</h2>${tall}</main>`);
    expect(example, `${what} has a target in its <main>`).toContain('id="target"');
    for (const { width, touch } of [
      { width: 1440, touch: false },
      { width: 641, touch: false },
      { width: 640, touch: false },
      { width: 390, touch: false },
      { width: 1024, touch: true },
      { width: 641, touch: true },
      { width: 640, touch: true },
      { width: 390, touch: true },
    ]) {
      const page = await open(
        browser,
        "console",
        { example, dark: false, lang: "en" },
        { ...desktop, width, touch, reducedMotion: true },
      );
      const at = await page.evaluate(() => {
        const box = (selector: string): DOMRect => {
          const found = document.querySelector(selector);
          if (found === null) {
            throw new Error(`the page has no ${selector}`);
          }
          return found.getBoundingClientRect();
        };
        document.querySelector("#target")?.scrollIntoView();
        const bar = box(".cui-console-canvas-bar");
        return { scrolled: window.scrollY, top: bar.top, bottom: bar.bottom, target: box("#target").top };
      });
      const where = `${what}, ${String(width)}px, ${touch ? "a finger" : "a mouse"}`;
      expect(at.scrolled, `${where}: the page scrolled`).toBeGreaterThan(0);
      expect(at.top, `${where}: the bar stays at the window's top`).toBe(0);
      if (at.target < at.bottom) {
        covered.push(`${where}: the target at ${String(at.target)}px, the bar to ${String(at.bottom)}px`);
      }
      await page.context().close();
    }
  }
  expect(covered, "targets that stand under the bar").toEqual([]);
});

// a console page on the console's sheet as it ships, the given markup its body
async function consolePage(browser: Browser, body: string, options: Partial<PageOptions> = {}): Promise<Page> {
  return openDocument(browser, sweepDocument(readShipped("console"), `<div class="cui-console-page">${body}</div>`), {
    ...desktop,
    ...options,
  });
}

test("a strip's cell on a <button> starts its label and its detail at its start edge, as one on an <a> does", async ({
  browser,
}) => {
  // the UA sheet centers a <button>'s text, which the lines a cell places in it would inherit
  const cell = (tag: "button" | "a"): string =>
    `<${tag} ${tag === "button" ? 'type="button"' : 'href="#shot-1-1"'} id="on-${tag}" class="cui-console-strip-item"><span class="cui-console-strip-picture"></span><span class="cui-console-strip-label">1-1</span><span class="cui-console-strip-detail">In 12 shots</span></${tag}>`;
  const page = await consolePage(
    browser,
    `<nav class="cui-console-strip" aria-label="Shots"><div class="cui-console-strip-group">${cell("button")}${cell("a")}</div></nav>`,
  );
  for (const [tag, what] of [
    ["button", "a <button>"],
    ["a", "an <a>"],
  ] as const) {
    for (const [part, selector] of [
      ["cell", `#on-${tag}`],
      ["label", `#on-${tag} > .cui-console-strip-label`],
      ["detail", `#on-${tag} > .cui-console-strip-detail`],
    ] as const) {
      const got = await one(page, selector, "text-align");
      expect(
        same("text-align", got, "start"),
        `a strip's cell on ${what}: its ${part} aligns its text to the start edge, and reads ${got}`,
      ).toBe(true);
    }
  }
  await page.context().close();
});

// each size of a console button: the attribute that names it, the height of its one line, the height of two (the two
// lines and the padding above and below), and the width of the box a label of two words takes two lines in: narrower than
// the two on one line, each word fitting a line alone
const buttonSizes = [
  { size: "sm", attribute: ' data-size="sm"', oneLine: 22, twoLines: 32, box: 90 },
  { size: "md", attribute: "", oneLine: 30, twoLines: 46, box: 90 },
  { size: "lg", attribute: ' data-size="lg"', oneLine: 40, twoLines: 60, box: 120 },
] as const;

const button = (id: string, label: string, attribute = "", icon = false): string =>
  `<button type="button" id="${id}" class="cui-console-button${icon ? " cui-console-button-icon" : ""}"${attribute}>${label}</button>`;

const mark = `<svg xmlns="http://www.w3.org/2000/svg" width="1em" height="1em" viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="10"/></svg>`;

const oneLineButtons = `${buttonSizes.map(({ size, attribute }) => button(`one-${size}`, "Buy", attribute)).join("")}${button("one-icon", mark, "", true)}`;

const twoLineButtons = buttonSizes
  .map(
    ({ size, attribute, box }) =>
      `<div style="width: ${String(box)}px">${button(`two-${size}`, "Generate Again", attribute)}</div>`,
  )
  .join("");

interface ButtonBox {
  readonly height: number;
  // what the button shows of its content, and what the content takes
  readonly shown: number;
  readonly content: number;
  readonly above: number;
  readonly below: number;
  // the lines its label takes
  readonly lines: number;
}

// Every function it calls is inside it: page.evaluate sends its source alone
function readButton(selector: string): ButtonBox {
  const el = document.querySelector(selector);
  if (!(el instanceof HTMLElement)) {
    throw new Error(`no element for ${selector}`);
  }
  const range = document.createRange();
  range.selectNodeContents(el);
  const computed = getComputedStyle(el);
  return {
    height: el.getBoundingClientRect().height,
    shown: el.clientHeight,
    content: el.scrollHeight,
    above: Number.parseFloat(computed.paddingTop),
    below: Number.parseFloat(computed.paddingBottom),
    lines: range.getClientRects().length,
  };
}

test("a console button of one line is exactly as tall as its size, on a mouse and 44px under a finger, and a label on two lines grows it with room above and below", async ({
  browser,
}) => {
  for (const touch of [false, true]) {
    const under = touch ? "under a finger" : "under a mouse";
    const page = await consolePage(browser, oneLineButtons + twoLineButtons, { touch });
    for (const { size, oneLine, twoLines } of buttonSizes) {
      const single = await page.evaluate(readButton, `#one-${size}`);
      expect(single.height, `a ${size} button of one line, ${under}: its height`).toBe(touch ? 44 : oneLine);
      expect(
        single.content <= single.shown,
        `a ${size} button of one line, ${under}: its content fits what it shows`,
      ).toBe(true);
      const wrapped = await page.evaluate(readButton, `#two-${size}`);
      const what = `a ${size} button whose label takes two lines, ${under}`;
      expect(wrapped.lines, `${what}: the lines its label takes`).toBe(2);
      // under a finger the least target holds where the two lines' height is under it
      expect(wrapped.height, `${what}: its height`).toBe(touch && twoLines < 44 ? 44 : twoLines);
      expect(wrapped.content <= wrapped.shown, `${what}: its content fits what it shows`).toBe(true);
      expect(wrapped.above, `${what}: its padding above`).toBeGreaterThan(0);
      expect(wrapped.below, `${what}: its padding below`).toBeGreaterThan(0);
    }
    const icon = await page.evaluate(readButton, "#one-icon");
    expect(icon.height, `an icon button, ${under}: its height`).toBe(touch ? 44 : 30);
    await page.context().close();
  }
});

test("in forced colors a console button of one line keeps its height at every size, the edge it draws there within it", async ({
  browser,
  browserName,
}) => {
  test.skip(
    browserName !== "chromium",
    "forced colors are Chromium's emulation alone (WebKit has none; Firefox's override is a launch preference)",
  );
  const page = await consolePage(browser, oneLineButtons, { forcedColors: true });
  for (const { size, oneLine } of buttonSizes) {
    const read = await style(page, `#one-${size}`, ["box-height", "border-top-width"]);
    expect(read["border-top-width"], `in forced colors, a ${size} button: its edge`).toBe("1px");
    expect(read["box-height"], `in forced colors, a ${size} button of one line: its height`).toBe(
      `${String(oneLine)}px`,
    );
  }
  expect(
    (await style(page, "#one-icon", ["box-height"]))["box-height"],
    "in forced colors, an icon button: its height",
  ).toBe("30px");
  await page.context().close();
});
