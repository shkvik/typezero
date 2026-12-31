import { readText } from "../../../shared/shared.js";

const text = readText();

function count(same) {
  let ways = new Array(25).fill(0);

  ways[0] = 1;

  for (const [index, symbol] of [...text].entries()) {
    const next = new Array(25).fill(0);

    for (let digit = 0; digit < 10; digit++) {
      const own =
        symbol === "_" ||
        (symbol === "X" ? digit === same : symbol === `${digit}`);
      const leading = digit === 0 && index === 0 && text.length > 1;

      if (own && !leading) {
        for (const [rest, way] of ways.entries()) {
          next[(rest * 10 + digit) % 25] += way;
        }
      }
    }

    ways = next;
  }

  return ways[0];
}

function main() {
  let answer = 0;

  for (let same = 0; same < (text.includes("X") ? 10 : 1); same++) {
    answer += count(same);
  }

  console.log(answer);
}

main();
