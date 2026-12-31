import { readInt, readText } from "../../../shared/shared.js";

const count = readInt();
const hamsters = [...readText()];
const standing = hamsters.filter((hamster) => hamster === "X").length;
const extra = standing - Math.trunc(count / 2);
const from = extra > 0 ? "X" : "x";
const to = extra > 0 ? "x" : "X";

function main() {
  let left = Math.abs(extra);

  console.log(left);

  const changed = hamsters.map((hamster) => {
    if (left > 0 && hamster === from) {
      left--;

      return to;
    }

    return hamster;
  });

  console.log(changed.join(""));
}

main();
