import { type Check, kit, look, record } from "../../../browser/harness/look.ts";
import { home } from "../../../reference/apple.com/records/home.ts";

const player = ".cui-console-player";
const overlay = ".cui-console-player-overlay";
const play = ".cui-console-player-play";
const bar = ".cui-console-player-bar";
const captions = "[popovertarget].cui-console-player-button";
const scrubber = ".cui-console-player-scrubber";
const darkened = "the top and the bottom alone, each clear again 40px past what stands on it";
const ring = (part: string): Check => ({
  target: part,
  want: record(home, "button", ["outline-style", "outline-color", "outline-width", "outline-offset"], {
    state: "focus-visible",
  }),
});

export const table = look(import.meta.dirname, [
  {
    name: "player",
    example: "player",
    widths: [1200],
    checks: [
      {
        target: player,
        want: kit("16 by 9, black beside a picture of another shape", {
          "box-width": "1200px",
          "box-height": "675px",
          "background-color": "rgb(0, 0, 0)",
        }),
      },
      {
        target: overlay,
        want: kit("nothing over the picture as a whole", {
          "background-color": "rgba(0, 0, 0, 0)",
          "background-image": "none",
        }),
      },
      {
        target: overlay,
        pseudo: "::before",
        want: kit(darkened, {
          "background-image":
            "linear-gradient(rgba(0, 0, 0, 0.7), rgba(0, 0, 0, 0.55) 46px, rgba(0, 0, 0, 0) 86px), linear-gradient(to top, rgba(0, 0, 0, 0.7), rgba(0, 0, 0, 0.55) 84px, rgba(0, 0, 0, 0) 124px)",
        }),
      },
      {
        target: ".cui-console-player-title",
        want: kit("over the darkened top", {
          "font-size": "15px",
          "font-weight": "600",
          color: "rgb(255, 255, 255)",
          "box-top": "20px",
          "box-left": "30px",
        }),
      },
      {
        target: play,
        want: kit("in the middle, on a disc of its own, as the picture under it is not darkened", {
          "box-width": "66px",
          "box-height": "66px",
          "border-top-left-radius": "50%",
          "background-color": "rgba(0, 0, 0, 0.48)",
          color: "rgb(255, 255, 255)",
          "box-left": "567px",
        }),
      },
      {
        target: `${play} > svg:nth-of-type(1)`,
        want: kit("a solid triangle at rest", { display: "block", "box-width": "34px" }),
      },
      { target: `${play} > svg:nth-of-type(2)`, want: kit("no bars at rest", { display: "none" }) },
      {
        target: play,
        state: "press",
        want: kit("smaller under the press", { transform: "matrix(0.9, 0, 0, 0.9, 0, 0)" }),
      },
      {
        target: captions,
        want: kit("24px, the least a target may be", {
          "box-width": "24px",
          "box-height": "24px",
          color: "rgba(255, 255, 255, 0.9)",
        }),
      },
      { target: captions, state: "hover", want: kit("white under the mouse", { color: "rgb(255, 255, 255)" }) },
      {
        target: bar,
        want: kit("its buttons, 12px over the scrubber and the times", {
          "row-gap": "12px",
          "box-height": "63px",
          "box-left": "30px",
        }),
      },
      {
        target: scrubber,
        want: kit("44px to press, of which the row takes 13", {
          "box-height": "44px",
          "margin-top": "-15.5px",
          "box-width": "1140px",
        }),
      },
    ],
  },
  { name: "player focused", example: "player", widths: [1200], inputs: [{ key: "Tab" }], checks: [ring(play)] },
  {
    name: "player captions focused",
    example: "player",
    widths: [1200],
    inputs: [{ key: "Tab" }, { key: "Tab" }],
    checks: [ring(captions)],
  },
  {
    name: "player captions",
    example: "player",
    widths: [1200],
    inputs: [{ click: captions }],
    checks: [
      {
        target: ".cui-console-popover",
        want: kit("over the picture, 8px above its button and reaching to its left", {
          "box-top": "444px",
          "box-left": "876px",
        }),
      },
    ],
  },
  {
    name: "player on a phone",
    example: "player",
    widths: [390],
    touch: true,
    checks: [
      { target: ".cui-console-player-title", want: kit("nearer the edges", { "box-top": "8px", "box-left": "16px" }) },
      { target: captions, want: kit("44px under a finger", { "box-width": "44px", "box-height": "44px" }) },
      { target: scrubber, want: kit("44px of its own", { "box-height": "44px", "margin-top": "0px" }) },
      {
        target: overlay,
        pseudo: "::before",
        want: kit("the bottom as far up as the taller buttons reach", {
          "background-image":
            "linear-gradient(rgba(0, 0, 0, 0.7), rgba(0, 0, 0, 0.55) 34px, rgba(0, 0, 0, 0) 74px), linear-gradient(to top, rgba(0, 0, 0, 0.7), rgba(0, 0, 0, 0.55) 110px, rgba(0, 0, 0, 0) 150px)",
        }),
      },
    ],
  },
  {
    name: "player playing",
    example: "playing",
    widths: [1200],
    checks: [
      { target: `${play} > svg:nth-of-type(1)`, want: kit("no triangle while it plays", { display: "none" }) },
      { target: `${play} > svg:nth-of-type(2)`, want: kit("two bars", { display: "block" }) },
      { target: `${play} > span:nth-of-type(1)`, want: kit("not named Play", { display: "none" }) },
      {
        target: `${play} > span:nth-of-type(2)`,
        want: kit("named Pause, read and not drawn", { display: "block", "clip-path": "inset(50%)" }),
      },
    ],
  },
  {
    name: "player forced colors",
    example: "player",
    forcedColors: true,
    widths: [1200],
    checks: [
      {
        target: overlay,
        pseudo: "::before",
        want: kit("nothing darkened, as each control has the theme's own ground", { display: "none" }),
      },
      {
        target: play,
        want: kit("a button of the theme's", {
          "background-color": "rgb(255, 255, 255)",
          color: "rgb(0, 0, 0)",
          "border-top-width": "1px",
        }),
      },
      { target: bar, want: kit("on the theme's ground", { "background-color": "rgb(255, 255, 255)" }) },
      {
        target: scrubber,
        want: kit("its track in the theme's colors, which would drop it as a picture of the page's own", {
          "forced-color-adjust": "none",
        }),
      },
    ],
  },
]);
