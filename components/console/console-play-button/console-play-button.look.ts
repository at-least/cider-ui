import { kit, look, record } from "../../../browser/harness/look.ts";
import { home } from "../../../reference/apple.com/records/home.ts";

const mark = ".cui-console-play-button:first-child";
const words = ".cui-console-play-button:last-child";
const glyph = " > .cui-console-play-button-glyph";
const played = "how far it is, clockwise from the top, on the kit's neutral fill";

export const table = look(import.meta.dirname, [
  {
    name: "play button",
    example: "play-button",
    widths: [1200, 390],
    checks: [
      {
        target: `${mark}${glyph}`,
        want: kit("the button's mark, filled", { "box-width": "16px", "box-height": "16px" }),
      },
      {
        target: `${mark}${glyph} > svg:first-child`,
        want: kit("a solid triangle at rest", { display: "block", fill: "oklch(0 0 0 / 0.85)", stroke: "none" }),
      },
      { target: `${mark}${glyph} > svg:last-child`, want: kit("no stop mark at rest", { display: "none" }) },
      { target: `${mark}${glyph}`, pseudo: "::before", want: kit("no ring at rest", { content: "none" }) },
      { target: `${words} > span:nth-child(2)`, want: kit("the word for playing it", { display: "block" }) },
      { target: `${words} > span:last-child`, want: kit("not the one for stopping it", { display: "none" }) },
    ],
  },
  {
    name: "play button focused",
    example: "play-button",
    widths: [1200],
    inputs: [{ key: "Tab" }],
    checks: [
      {
        target: mark,
        want: record(home, "button", ["outline-style", "outline-color", "outline-width", "outline-offset"], {
          state: "focus-visible",
        }),
      },
    ],
  },
  {
    name: "play button playing",
    example: "playing",
    widths: [1200],
    checks: [
      { target: `${mark}${glyph} > svg:first-child`, want: kit("no triangle while it plays", { display: "none" }) },
      {
        target: `${mark}${glyph} > svg:last-child`,
        want: kit("a square that its ring leaves room for", { "box-width": "10px", "box-height": "10px" }),
      },
      {
        target: `${mark}${glyph}`,
        pseudo: "::before",
        want: kit(played, {
          top: "-3px",
          "border-top-left-radius": "50%",
          "background-image": "conic-gradient(oklch(0 0 0 / 0.85) 40%, oklch(0.575 0.012 286 / 0.16) 0deg)",
        }),
      },
      { target: `${words} > span:nth-child(2)`, want: kit("the word for stopping it", { display: "none" }) },
      { target: `${words} > span:last-child`, want: kit("the word for stopping it", { display: "block" }) },
    ],
  },
  {
    name: "play button playing forced colors",
    example: "playing",
    forcedColors: true,
    widths: [1200],
    checks: [
      {
        target: `${mark}${glyph}`,
        pseudo: "::before",
        want: kit("the ring in the theme's colors, which would drop it as a picture of the page's own", {
          "forced-color-adjust": "none",
          "background-image": "conic-gradient(rgb(0, 0, 0) 40%, rgb(96, 0, 0) 0deg)",
        }),
      },
    ],
  },
  {
    name: "play button playing dark",
    example: "playing",
    dark: true,
    widths: [1200],
    checks: [
      {
        target: `${mark}${glyph}`,
        pseudo: "::before",
        chromiumAlone: "a gradient's stops, whose hue WebKit writes as 285.899994",
        want: kit(played, {
          "background-image": "conic-gradient(oklch(1 0 0 / 0.85) 40%, oklch(0.71 0.019 285.9 / 0.16) 0deg)",
        }),
      },
    ],
  },
]);
