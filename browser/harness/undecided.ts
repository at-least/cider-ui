// What axe says of an example, one line each, and the texts it cannot decide the contrast of
import { type LetOff, type LetOffList, letOffVerdict } from "./letoff.ts";

export interface Finding {
  readonly rule: string;
  // axe's word for what kept it from deciding, none where the rule is broken
  readonly undecided?: string;
  readonly target: string;
  readonly said: string;
  // a text's and its ground's, #rrggbb, where axe read both
  readonly colors?: { readonly fg: string; readonly bg: string };
}

export function findingLine({ rule, undecided, target, said, colors }: Finding): string {
  if (undecided === undefined) {
    return `${rule} ${target}: ${said}`;
  }
  const read = colors === undefined ? "" : ` (${colors.fg} on ${colors.bg})`;
  return `${rule} (undecided: ${undecided}) ${target}: ${said}${read}`;
}

interface Undecidable extends LetOff {
  readonly rule: string;
  readonly undecided: string;
}

const fieldUnderItsLabel = "the field is empty and its label, which axe judges, lies over its middle";

const overThePicture =
  "white over the darkened edge of a picture, a gradient of a pseudo-element, which axe reads no color of; it is black at 55 to 70% where the text stands (console-player.look.ts), on which white is 4.7:1 over a white picture";
const playerText = (example: string, target: string): Undecidable => ({
  example: `console-player/${example}`,
  rule: "color-contrast",
  target,
  undecided: "pseudoContent",
  reason: overThePicture,
});

export const undecidable: LetOffList<Undecidable> = {
  place: "browser/harness/undecided.ts's undecidable",
  said: ({ rule, undecided, target }) => `${rule} (undecided: ${undecided}) ${target}`,
  entries: [
    {
      example: "text-field/error",
      rule: "color-contrast",
      target: "#recipient",
      undecided: "emptyValue",
      reason: fieldUnderItsLabel,
    },
    {
      example: "text-field/long",
      rule: "color-contrast",
      target: "#email",
      undecided: "emptyValue",
      reason: fieldUnderItsLabel,
    },
    ...["player", "playing"].map((example) => playerText(example, "#film-title")),
    ...["player", "playing", "untitled"].flatMap((example) =>
      ["elapsed", "remaining"].map((part) => playerText(example, `span[data-player-part="${part}"]`)),
    ),
  ],
};

export interface Placed {
  // the surface and the pass it was read in
  readonly at: string;
  readonly finding: Finding;
}

export function undecidedVerdict(
  example: string,
  found: readonly Placed[],
  letOff: LetOffList<Undecidable> = undecidable,
): string[] {
  return letOffVerdict(
    example,
    found,
    letOff,
    (entry, { finding }) =>
      entry.rule === finding.rule && entry.undecided === finding.undecided && entry.target === finding.target,
    ({ at, finding }) =>
      `on the ${at}: ${findingLine(finding)}${finding.undecided === undefined ? "" : `: draw it so that axe can read it, or list it in ${letOff.place} with the reason`}`,
  );
}
