import { readText } from "../../../shared/shared.js";

function digits(text) {
  const counts = new Array(10).fill(0);

  for (const symbol of text) {
    const digit = Number(symbol);

    counts[digit === 9 ? 6 : digit === 5 ? 2 : digit] += 1;
  }

  return counts;
}

const wanted = digits(readText());
const pieces = digits(readText());

function main() {
  let instances = 200;

  for (const [digit, count] of wanted.entries()) {
    if (count > 0) {
      instances = Math.min(instances, Math.trunc(pieces[digit] / count));
    }
  }

  console.log(instances);
}

main();
