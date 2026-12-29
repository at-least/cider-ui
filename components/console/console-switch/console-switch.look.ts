import { kit, look, record, tb } from "../../../browser/harness/look.ts";
import { home } from "../../../reference/apple.com/records/home.ts";
import { tokens } from "../../../reference/asc/records/tokens.ts";

const off = "label:nth-child(1)";
const on = "label:nth-child(2)";
const disabled = "label:nth-child(3)";
const disabledOn = "label:nth-child(4)";
const track = ".cui-console-switch-track";
const input = ".cui-console-switch-input";

export const table = look(import.meta.dirname, [
  {
    name: "switch",
    example: "switch",
    widths: [1200, 390],
    checks: [
      {
        target: `${off} ${track}`,
        want: kit("the toolkit's md toggle, 30 by 18px, its ends round", {
          "box-width": "30px",
          "box-height": "18px",
          "border-top-left-radius": "9px",
        }),
      },
      {
        target: `${off} ${track}`,
        want: kit(
          "off, its edge the field's, 3:1 on the page (decision 21), where the toolkit's shadow of 1px is 1.3:1; on the secondary fill",
          {
            "border-top-width": "1px",
            "border-top-color": "oklch(0.359 0.012 285.8 / 0.58)",
            "background-color": "oklch(0.575 0.012 286 / 0.16)",
          },
        ),
      },
      {
        target: `${off} ${track}`,
        pseudo: "::before",
        want: kit("off, the knob white, 16px, at the start of the track, inside its edge", {
          width: "16px",
          height: "16px",
          left: "0px",
          top: "0px",
          translate: "none",
          "background-color": "oklch(1 0 0 / 0.95)",
          "box-shadow": "oklch(0.575 0.012 286 / 0.16) 0px 2px 1px 0px",
        }),
      },
      {
        target: `${on} ${track}`,
        want: kit("on, the brand's flat blue, its edge gone into it", {
          "background-color": "oklch(0.542 0.162 251.9)",
          "border-top-color": "rgba(0, 0, 0, 0)",
        }),
      },
      {
        target: `${on} ${track}`,
        pseudo: "::before",
        want: kit(
          "on, the knob at the track's end; it slides there on the toolkit's spring, its colors changing at once (rule 10)",
          { translate: "12px", "transition-property": "translate", "transition-duration": "0.25s" },
        ),
      },
      {
        target: off,
        want: tb(tokens, {
          "font-size": "component-Label-variant-controlSize-md-inline-on-textStyle-fontSize",
          "line-height": "component-Label-variant-controlSize-md-inline-on-textStyle-lineHeight",
          "font-weight": "component-Label-variant-controlSize-md-inline-on-textStyle-fontWeight",
          color: "component-Label-color",
        }),
      },
      { target: off, want: kit("6px from its words, as the checkbox", { "column-gap": "6px" }) },
      ...[disabled, disabledOn].flatMap((target) => [
        { target: `${target} ${track}`, want: kit("a disabled switch at half its strength", { opacity: "0.5" }) },
        {
          target,
          want: kit("a disabled switch's words the disabled label, as the checkbox's", {
            color: "oklch(0.359 0.012 285.8 / 0.39)",
          }),
        },
      ]),
      {
        target: `${off} ${input}`,
        want: kit("the input transparent, over the track and as large", {
          opacity: "0",
          "box-width": "30px",
          "box-height": "18px",
          "box-left": "0px",
        }),
      },
    ],
  },
  {
    name: "switch focus",
    example: "switch",
    widths: [1200],
    inputs: [{ key: "Tab" }],
    checks: [
      {
        target: `${off} ${track}`,
        want: record(home, "button", ["outline-style", "outline-color", "outline-width", "outline-offset"], {
          state: "focus-visible",
        }),
      },
    ],
  },
  {
    name: "switch touch",
    example: "switch",
    touch: true,
    widths: [390],
    checks: [
      {
        target: `${off} ${input}`,
        want: kit("44px square under a finger, centered on the track", {
          "box-width": "44px",
          "box-height": "44px",
          "box-left": "-7px",
        }),
      },
      { target: `${off} ${track}`, want: kit("the track as it is", { "box-width": "30px", "box-height": "18px" }) },
      { target: off, want: kit("its row holds the input's 44px", { "box-height": "44px" }) },
    ],
  },
  {
    name: "switch forced colors",
    example: "switch",
    forcedColors: true,
    widths: [1200],
    checks: [
      { target: `${off} ${track}`, want: kit("off, its edge drawn", { "border-top-style": "solid" }) },
      {
        target: `${off} ${track}`,
        pseudo: "::before",
        want: kit("off, the knob in the text's color on the page's", { "background-color": "rgb(0, 0, 0)" }),
      },
      {
        target: `${on} ${track}`,
        want: kit("on, the track the system's Highlight", { "background-color": "rgba(5, 0, 73, 0.8)" }),
      },
      {
        target: `${on} ${track}`,
        pseudo: "::before",
        want: kit("on, the knob its HighlightText", { "background-color": "rgb(255, 255, 255)" }),
      },
      { target: disabled, want: kit("disabled, its words GrayText", { color: "rgb(96, 0, 0)" }) },
    ],
  },
  {
    name: "switch dark",
    example: "switch",
    dark: true,
    widths: [1200],
    checks: [
      {
        target: `${off} ${track}`,
        want: kit("the dark side: its edge at 0.42, its fill derived (decisions 18, 21)", {
          "border-top-color": "oklch(0.879 0.015 286.1 / 0.42)",
          "background-color": "oklch(0.71 0.019 285.9 / 0.16)",
        }),
      },
      {
        target: `${on} ${track}`,
        want: kit("the dark blue, fitted (decision 21)", { "background-color": "oklch(0.512 0.203 260.5)" }),
      },
      {
        target: `${off} ${track}`,
        pseudo: "::before",
        want: kit("the knob white in dark too", { "background-color": "oklch(1 0 0 / 0.95)" }),
      },
    ],
  },
]);
