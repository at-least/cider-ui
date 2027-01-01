import { kit, look, record } from "../../../browser/harness/look.ts";
import { home } from "../../../reference/apple.com/records/home.ts";

const strip = ".cui-console-strip";
const group = ".cui-console-strip-group:first-child";
const item = (place: number): string => `${group} > .cui-console-strip-item:nth-of-type(${String(place)})`;
const first = item(1);
const current = '.cui-console-strip-item[aria-current="true"]';
const waiting = '.cui-console-strip-mark[data-state="waiting"]';
const working = '.cui-console-strip-mark[data-state="working"]';
const picture = " > .cui-console-strip-picture";
const label = " > .cui-console-strip-label";
const tip = " > .cui-console-strip-tip";
const undrawn = ".cui-console-strip-group:nth-child(2) > .cui-console-strip-item:last-child";

export const table = look(import.meta.dirname, [
  {
    name: "strip",
    example: "strip",
    widths: [1440, 390],
    checks: [
      {
        target: strip,
        want: kit("one row, scrolled sideways alone, that rests with a cell at its start", {
          "grid-auto-flow": "column",
          "overflow-x": "auto",
          "scroll-snap-type": "x mandatory",
          "column-gap": "24px",
        }),
      },
      {
        target: strip,
        want: kit("inside a page of no margins, which would scroll sideways by what reached out of it", {
          "margin-left": "0px",
          "margin-right": "0px",
        }),
      },
      { target: group, want: kit("a group's cells half as far apart as the groups", { "column-gap": "12px" }) },
      {
        target: `${first}${picture}`,
        want: kit("16:9, at the width that has eight cells across 1440px, cut to fill", {
          "box-width": "150px",
          "box-height": "84.375px",
          "object-fit": "cover",
          "object-position": "50% 50%",
          "border-top-left-radius": "12px",
        }),
      },
      {
        target: first,
        want: kit("a clear 2px edge 2px out from the picture, so that the current cell's ring takes no room", {
          "border-top-width": "2px",
          "border-top-color": "rgba(0, 0, 0, 0)",
          "padding-top": "2px",
          "scroll-snap-align": "start",
          "box-width": "158px",
        }),
      },
      {
        target: first,
        want: kit(
          "its words started at its start edge on a <button> too, as on an <a>: the UA sheet centers a button's text, which the label and the detail inherit",
          { "text-align": "start" },
        ),
      },
      {
        target: current,
        want: kit("ringed in the brand's color, so that its picture shows whole", {
          "border-top-color": "oklch(0.542 0.162 251.9)",
        }),
      },
      {
        target: `${first}${label}`,
        want: kit("a line of 11 on 13px under the picture, cut to its width", {
          "font-size": "11px",
          "line-height": "13px",
          color: "oklch(0.359 0.012 285.8 / 0.76)",
          "text-overflow": "ellipsis",
          "white-space": "nowrap",
          "box-width": "150px",
        }),
      },
      {
        target: waiting,
        want: kit("an orange of its own, as the warning's label is brown on white, ringed in the page's ground", {
          "background-color": "oklch(0.642 0.167 49.1)",
          "border-top-color": "oklch(1 0 0)",
          "border-top-width": "2px",
          "box-width": "16px",
          "box-height": "16px",
          top: "8px",
          right: "8px",
        }),
      },
      { target: working, want: kit("a gray dot", { "background-color": "oklch(0.359 0.012 285.8 / 0.76)" }) },
      {
        target: `${undrawn}${picture}`,
        want: kit("an empty box as large, edged so that it shows on a card too", {
          "box-width": "150px",
          "box-height": "84.375px",
          "background-color": "oklch(0.575 0.012 286 / 0.12)",
          "outline-width": "1px",
        }),
      },
      { target: `${first}${tip}`, want: kit("no line over it at rest", { display: "none" }) },
    ],
  },
  {
    name: "strip hovered",
    example: "strip",
    widths: [1200],
    checks: [
      {
        target: `${first}${tip}`,
        state: "hover",
        on: first,
        want: kit("its line while the pointer is on it, after half a second, so that one passing by raises none", {
          display: "block",
          visibility: "visible",
          "transition-delay": "0.5s",
        }),
      },
    ],
  },
  {
    name: "strip focused",
    example: "files",
    widths: [1200],
    inputs: [{ key: "Tab" }],
    checks: [
      {
        target: first,
        want: record(home, "button", ["outline-style", "outline-color", "outline-width", "outline-offset"], {
          state: "focus-visible",
        }),
      },
      {
        target: `${first}${tip}`,
        want: kit("the keyboard has the line too, at once, on the popover's ground and clear of the strip's own clip", {
          display: "block",
          visibility: "visible",
          position: "fixed",
          "max-width": "280px",
          "font-size": "13px",
          "background-color": "oklch(1 0 0)",
        }),
      },
    ],
  },
  {
    name: "strip small",
    example: "small",
    widths: [1200],
    checks: [{ target: `${first}${picture}`, want: kit("eleven across 1440px", { "box-width": "110px" }) }],
  },
  {
    name: "strip large",
    example: "large",
    widths: [1200],
    checks: [{ target: `${first}${picture}`, want: kit("six across 1440px", { "box-width": "220px" }) }],
  },
  {
    name: "strip files",
    example: "files",
    widths: [1200],
    checks: [
      {
        target: strip,
        want: kit("out into the content's margin by its own padding, so that its first picture stands on the edge", {
          "margin-left": "-15px",
          "margin-right": "-15px",
        }),
      },
      {
        target: `${first}${picture}`,
        want: kit("a wide picture cut to its left edge", { "object-position": "0% 50%", opacity: "1" }),
      },
      { target: `${item(2)}${picture}`, want: kit("the picture of one in no use at half", { opacity: "0.5" }) },
      { target: `${item(2)}${label}`, want: kit("its words whole, as they are to be read", { opacity: "1" }) },
      {
        target: group,
        want: kit("room for the second line, and none for a title", { "padding-bottom": "27px", "padding-top": "0px" }),
      },
    ],
  },
  {
    name: "strip dark",
    example: "strip",
    dark: true,
    widths: [1200],
    checks: [
      {
        target: waiting,
        want: kit("as clear an orange on black, ringed in it", {
          "background-color": "oklch(0.782 0.171 67.2)",
          "border-top-color": "oklch(0 0 0)",
        }),
      },
      {
        target: current,
        want: kit("the dark side derived (decision 18)", { "border-top-color": "oklch(0.512 0.203 260.5)" }),
      },
    ],
  },
  {
    name: "strip forced colors",
    example: "strip",
    forcedColors: true,
    widths: [1200],
    checks: [
      {
        target: current,
        want: kit("the theme's Highlight, as a current tab's", { "border-top-color": "rgba(5, 0, 73, 0.8)" }),
      },
      {
        target: first,
        want: kit("the ground's color, as a clear edge is drawn in the text's", {
          "border-top-color": "rgb(255, 255, 255)",
        }),
      },
      { target: waiting, want: kit("the theme's text color", { "background-color": "rgb(0, 0, 0)" }) },
      {
        target: working,
        want: kit("its GrayText, so that the two stay apart", { "background-color": "rgb(96, 0, 0)" }),
      },
    ],
  },
]);
