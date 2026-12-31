import { readInt } from "../../shared/shared.js";

const kSmall =
  "zero one two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen sixteen seventeen eighteen nineteen".split(
    " ",
  );
const kTens = "twenty thirty forty fifty sixty seventy eighty ninety".split(
  " ",
);

function named(score) {
  const small = kSmall[score];
  if (small !== undefined) {
    return small;
  }

  const tens = kTens[Math.trunc(score / 10) - 2] ?? "";

  return score % 10 === 0 ? tens : `${tens}-${kSmall[score % 10] ?? ""}`;
}

console.log(named(readInt()));
