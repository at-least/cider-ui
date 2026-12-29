import { kit, look } from "../../../browser/harness/look.ts";

const popover = ".cui-console-popover";
const button = "[commandfor]";
const open = [{ click: button }];

export const table = look(import.meta.dirname, [
  {
    name: "popover closed",
    example: "popover",
    widths: [1200],
    checks: [{ target: popover, want: kit("closed until its button opens it", { display: "none" }) }],
  },
  {
    name: "popover",
    example: "popover",
    widths: [1200],
    inputs: open,
    checks: [
      {
        target: popover,
        want: kit("the toolkit's stroked popover, whose record the kit does not hold", {
          "background-color": "oklch(1 0 0)",
          "box-shadow":
            "oklch(0 0 0 / 0.04) 0px 16px 35px 0px, oklch(0 0 0 / 0.15) 0px 0px 0px 0.5px, oklch(1 0 0 / 0.24) 0px 1px 1px -1px inset",
          "border-top-left-radius": "25px",
          "min-width": "240px",
          "max-height": "435px",
        }),
      },
      {
        target: popover,
        want: kit("16px in, the console's 13 on 18px, 350px at its widest, scrolling past its tallest", {
          "padding-top": "16px",
          "padding-left": "16px",
          "font-size": "13px",
          "line-height": "18px",
          color: "oklch(0 0 0 / 0.85)",
          "max-width": "350px",
          "overflow-y": "auto",
        }),
      },
      { target: popover, want: kit("its parts stacked, 8px apart", { "flex-direction": "column", "row-gap": "8px" }) },
      {
        target: popover,
        want: kit("8px under its button, centered on it", { "box-top": "38px" }),
      },
    ],
  },
  {
    name: "popover low",
    example: "popover-low",
    widths: [1200],
    inputs: open,
    checks: [
      {
        target: popover,
        want: kit("above its button, where there is no room below", { "box-top": "647px" }),
      },
    ],
  },
  {
    name: "popover phone",
    example: "popover",
    widths: [390],
    inputs: open,
    checks: [
      {
        target: popover,
        want: kit("on a phone, a smaller corner, and 85% of the window at most", {
          "border-top-left-radius": "14px",
          "max-width": "331.5px",
        }),
      },
    ],
  },
  {
    name: "popover forced colors",
    example: "popover",
    forcedColors: true,
    widths: [1200],
    inputs: open,
    checks: [
      {
        target: popover,
        want: kit("a 1px edge, as forced colors drop its shadow and its ground is the page's", {
          "border-top-width": "1px",
          "border-top-style": "solid",
          "border-top-color": "rgb(0, 0, 0)",
          "box-shadow": "none",
        }),
      },
    ],
  },
  {
    name: "popover dark",
    example: "popover",
    dark: true,
    widths: [1200],
    inputs: open,
    checks: [
      {
        target: popover,
        want: kit("the dark side derived (decision 18)", {
          "background-color": "oklch(0 0 0)",
          color: "oklch(1 0 0 / 0.85)",
        }),
      },
    ],
  },
]);
