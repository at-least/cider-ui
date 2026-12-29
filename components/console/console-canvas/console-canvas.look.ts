import { kit, look, record } from "../../../browser/harness/look.ts";
import { home } from "../../../reference/apple.com/records/home.ts";

const bar = ".cui-console-canvas-bar";

export const table = look(import.meta.dirname, [
  {
    name: "a bar at the window's top",
    example: "canvas",
    widths: [1440, 1025, 1024, 641],
    checks: [
      {
        target: bar,
        want: kit("one row of 50px, to the window's edges, padded as the console's column is", {
          position: "sticky",
          top: "0px",
          "box-top": "0px",
          "box-left": "0px",
          "box-width": { 1440: "1440px", 1025: "1025px", 1024: "1024px", 641: "641px" },
          "box-height": "50px",
          "padding-left": { 1440: "40px", 1025: "40px", 1024: "24px", 641: "24px" },
        }),
      },
      {
        target: bar,
        want: kit("the card's ground over what scrolls under it", {
          "background-color": "oklch(0.968 0.001 286.4)",
        }),
      },
      { target: `${bar} > h1`, want: kit("the title in the window's middle", { "text-align": "center" }) },
      {
        target: "html",
        want: kit("what Tab brings into view stands clear of the bar", { "scroll-padding-top": "50px" }),
      },
    ],
  },
  {
    name: "a narrow bar",
    example: "canvas",
    widths: [640, 390],
    checks: [
      {
        target: `${bar} > h1`,
        want: kit("the title in a row of its own", {
          "text-align": "start",
          "box-left": "16px",
          "grid-row-start": "2",
        }),
      },
      { target: `${bar} > .cui-console-canvas-actions`, want: kit("beside the back link", { "grid-row-start": "1" }) },
    ],
  },
  {
    name: "tabs beside the back link",
    example: "tabs",
    widths: [1440, 390],
    checks: [
      {
        target: `${bar} > .cui-console-tabs`,
        want: kit("in the back link's row, the bar's edge their only line", {
          "grid-row-start": "1",
          "grid-column-start": "2",
          "border-bottom-width": "0px",
        }),
      },
    ],
  },
  {
    name: "the back link under the keyboard",
    example: "canvas",
    widths: [1200],
    checks: [
      {
        target: `${bar} > .cui-console-link-back`,
        state: "focus",
        want: record(home, "button", ["outline-style", "outline-color", "outline-width", "outline-offset"], {
          state: "focus-visible",
        }),
      },
    ],
  },
]);
