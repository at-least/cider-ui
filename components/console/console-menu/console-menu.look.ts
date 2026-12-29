import { kit, look, record } from "../../../browser/harness/look.ts";
import { home } from "../../../reference/apple.com/records/home.ts";

const open = [{ click: "[commandfor]" }];
const item = "a.cui-console-menu-item:first-of-type";
const button = "button.cui-console-menu-item[popovertarget]";
const closed = ".cui-console-menu-item[aria-disabled]";
const reason = ".cui-console-menu-reason";
const second = ".cui-console-menu + .cui-console-menu";
const checked = `${second} [aria-pressed="true"]`;
const unchecked = `${second} [aria-pressed="false"]`;

export const table = look(import.meta.dirname, [
  {
    name: "menu",
    example: "actions",
    widths: [1200],
    inputs: open,
    checks: [
      {
        target: item,
        want: kit("the former menu's item: 13 on 18px at 500, 36px high, its ends round", {
          "font-size": "13px",
          "line-height": "18px",
          "font-weight": "500",
          color: "oklch(0 0 0 / 0.85)",
          "box-height": "36px",
          "padding-left": "15px",
          "border-top-left-radius": "18px",
          "background-color": "rgba(0, 0, 0, 0)",
        }),
      },
      {
        target: button,
        want: kit("a button's words where a link's are", { "text-align": "start", "box-height": "36px" }),
      },
      {
        target: button,
        state: "hover",
        want: kit("under the mouse, the faint fill", { "background-color": "oklch(0.575 0.012 286 / 0.08)" }),
      },
      {
        target: closed,
        want: kit("closed, its words the disabled label", {
          color: "oklch(0.359 0.012 285.8 / 0.39)",
          cursor: "default",
          "background-color": "rgba(0, 0, 0, 0)",
        }),
      },
      {
        target: closed,
        state: "hover",
        want: kit("closed, no fill under the mouse", { "background-color": "rgba(0, 0, 0, 0)" }),
      },
      {
        target: reason,
        want: kit("why it is closed: a line of its own, in the secondary label, which is read", {
          display: "block",
          "font-size": "12px",
          "line-height": "16px",
          color: "oklch(0.359 0.012 285.8 / 0.76)",
        }),
      },
    ],
  },
  {
    name: "menu columns",
    example: "choices",
    widths: [1200],
    inputs: open,
    checks: [
      {
        target: second,
        want: kit("columns 16px apart, a hairline between", {
          "margin-left": "8px",
          "padding-left": "8px",
          "border-left-width": "1px",
          "border-left-style": "solid",
        }),
      },
      { target: `${checked} svg`, want: kit("the chosen item's check mark", { visibility: "visible", width: "13px" }) },
      {
        target: `${unchecked} svg`,
        want: kit("the others keep its room, so that the words stand in line", { visibility: "hidden", width: "13px" }),
      },
      { target: "a[aria-current] svg", want: kit("a chosen link's check mark", { visibility: "visible" }) },
      { target: "a:not([aria-current]) svg", want: kit("another link's room", { visibility: "hidden" }) },
      {
        target: ".cui-console-menu-title",
        want: kit("a column's title, in the secondary label", {
          "font-size": "13px",
          "padding-left": "15px",
          color: "oklch(0.359 0.012 285.8 / 0.76)",
        }),
      },
      {
        target: ".cui-console-popover",
        want: kit("two columns are held by the window and not by one column's 350px", { "max-width": "1020px" }),
      },
    ],
  },
  {
    name: "menu focus",
    example: "actions",
    widths: [1200],
    inputs: [...open, { key: "Tab" }],
    checks: [
      {
        target: item,
        want: record(home, "button", ["outline-style", "outline-color", "outline-width", "outline-offset"], {
          state: "focus-visible",
        }),
      },
    ],
  },
  {
    name: "menu focus on a closed item",
    example: "actions",
    widths: [1200],
    inputs: [...open, { key: "Tab" }, { key: "Tab" }, { key: "Tab" }],
    checks: [
      { target: closed, want: kit("Tab reaches a closed item, so its reason is heard", { "outline-style": "solid" }) },
    ],
  },
  {
    name: "menu escape",
    example: "actions",
    widths: [1200],
    inputs: [...open, { key: "Tab" }, { key: "Escape" }],
    checks: [{ target: ".cui-console-popover", want: kit("Escape closes it", { display: "none" }) }],
  },
  {
    name: "menu press",
    example: "choices",
    widths: [1200],
    inputs: [...open, { click: checked }],
    checks: [{ target: ".cui-console-popover", want: kit("a press of a button closes it", { display: "none" }) }],
  },
  {
    name: "menu phone",
    example: "actions",
    touch: true,
    widths: [390],
    inputs: open,
    checks: [
      {
        target: item,
        want: kit("a finger's 44px, its words at 16px", {
          "box-height": "44px",
          "font-size": "16px",
          "line-height": "21px",
        }),
      },
    ],
  },
  {
    name: "menu forced colors",
    example: "actions",
    forcedColors: true,
    widths: [1200],
    inputs: open,
    checks: [
      { target: closed, want: kit("closed, its words GrayText", { color: "rgb(96, 0, 0)" }) },
      { target: reason, want: kit("why, in the text's color", { color: "rgb(0, 0, 0)" }) },
    ],
  },
  {
    name: "menu dark",
    example: "actions",
    dark: true,
    widths: [1200],
    inputs: open,
    checks: [
      { target: item, want: kit("the dark side derived (decision 18)", { color: "oklch(1 0 0 / 0.85)" }) },
      { target: reason, want: kit("the dark secondary label", { color: "oklch(0.879 0.015 286.1 / 0.63)" }) },
    ],
  },
]);
