import { maxBig, readBigTriple } from "../../../shared/shared.js";

const [from, to, most] = readBigTriple();

function common(a, b) {
  return b === 0n ? a : common(b, a % b);
}

function seconds(start, goal) {
  const steps = [0n];

  for (let value = goal + 1n; value <= start; value++) {
    let least = value - 1n;

    for (let divisor = 2n; divisor <= most; divisor++) {
      const next = value - (value % divisor);

      if (next >= goal && next < least) {
        least = next;
      }
    }

    steps.push((steps[least - goal] ?? 0) + 1n);
  }

  return steps[start - goal] ?? 0;
}

function main() {
  let block = 1n;

  for (let divisor = 2n; divisor <= most; divisor++) {
    block = (block / maxBig(1n, common(block, divisor))) * divisor;
  }

  if (block > 0n) {
    const blocks = from / block - to / block;

    if (blocks === 0n) {
      console.log(String(seconds(from % block, to % block)));
    } else {
      const middle = blocks > 1n ? (blocks - 1n) * seconds(block, 0n) : 0n;

      console.log(
        String(seconds(from % block, 0n) + middle + seconds(block, to % block)),
      );
    }
  }
}

main();
