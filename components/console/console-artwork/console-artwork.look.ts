import { type Check, kit, look } from "../../../browser/harness/look.ts";

const picture = "img.cui-console-artwork";
const words = "span.cui-console-artwork";

const seen = "seen on a gray card too: one step darker than the card, a thin line inside its edge";

const edge = (color: string): Check[] =>
  [picture, words].map((target) => ({
    target,
    want: kit(seen, {
      "outline-style": "solid",
      "outline-width": "1px",
      "outline-offset": "-1px",
      "outline-color": color,
    }),
  }));

export const table = look(import.meta.dirname, [
  {
    name: "artwork",
    example: "artwork",
    widths: [1200, 390],
    checks: [
      {
        target: picture,
        want: kit("as wide as its column, 16:9, the picture cropped to fill it, its corners a card's inside one", {
          "border-top-left-radius": "12px",
          "box-width": "101.328px",
          "box-height": "57px",
          "object-fit": "cover",
        }),
      },
      {
        target: words,
        want: kit("no picture: its words centered in the same box, the secondary label at the xs size", {
          "box-width": "101.328px",
          "box-height": "57px",
          display: "flex",
          "align-items": "center",
          "justify-content": "center",
          "text-align": "center",
          "font-size": "11px",
          "line-height": "13px",
          color: "oklch(0.359 0.012 285.8 / 0.76)",
        }),
      },
    ],
  },
  {
    name: "artwork on a card",
    example: "card",
    widths: [1200],
    checks: [
      { target: words, want: kit(seen, { "background-color": "oklch(0.575 0.012 286 / 0.12)" }) },
      ...edge("oklch(0.359 0.012 285.8 / 0.18)"),
    ],
  },
  {
    name: "artwork dark",
    example: "card",
    dark: true,
    widths: [1200],
    checks: [
      {
        target: words,
        want: kit("the dark side derived (tokens.css, decision 18)", {
          "background-color": "oklch(0.71 0.019 285.9 / 0.12)",
          color: "oklch(0.879 0.015 286.1 / 0.63)",
        }),
      },
      ...edge("oklch(0.879 0.015 286.1 / 0.18)"),
    ],
  },
  {
    name: "artwork forced colors",
    example: "card",
    forcedColors: true,
    widths: [1200],
    checks: [
      {
        target: words,
        want: kit("in forced colors, which strip its ground, its line holds the box", {
          "outline-style": "solid",
          "outline-width": "1px",
        }),
      },
    ],
  },
]);
