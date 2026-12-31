import {
  Factorials,
  Table,
  multiply,
  readInt,
  readInts,
} from "../../../shared/shared.js";

const kModulo = 1000000007;

readInt();

const labels = readInts().sort((a, b) => a - b);
const factorials = new Factorials(100, kModulo);
const divides = (one, other) => one > 0 && one !== other && other % one === 0;

function component(start) {
  const found = [start];

  for (let head = 0; head < found.length; head++) {
    const label = found[head];

    for (const other of labels) {
      const isLinked = divides(label, other) || divides(other, label);

      if (isLinked && !found.includes(other)) {
        found.push(other);
      }
    }
  }

  return found;
}

function piles(masks, sources) {
  const full = (1 << sources) - 1;
  const size = masks.length;
  const ways = new Table(full + 1, size + 1, 0);

  for (const mask of masks) {
    ways.add(mask, 1, 1);
  }

  for (let seen = 1; seen <= full; seen++) {
    const inside = masks.filter((mask) => (mask & seen) === mask).length;
    const outside = masks.filter(
      (mask) => (mask & seen) !== 0 && (mask & seen) !== mask,
    );

    for (let taken = 1; taken < size; taken++) {
      const count = ways.get(seen, taken) % kModulo;

      if (count === 0) {
        continue;
      }

      if (inside > taken) {
        ways.add(seen, taken + 1, multiply(count, inside - taken, kModulo));
      }

      for (const mask of outside) {
        ways.add(seen | mask, taken + 1, count);
      }
    }
  }

  return ways.get(full, size) % kModulo;
}

const visited = new Set();

function main() {
  let total = 0;
  let answer = 1;

  for (const label of labels) {
    if (visited.has(label)) {
      continue;
    }

    const boxes = component(label);

    boxes.forEach((box) => {
      visited.add(box);
    });

    const isSource = (box) => !boxes.some((other) => divides(other, box));
    const sources = boxes.filter((box) => isSource(box));
    const masks = boxes
      .filter((box) => !isSource(box))
      .map((box) =>
        sources.reduce(
          (mask, source, index) =>
            mask | (divides(source, box) ? 1 << index : 0),
          0,
        ),
      );

    if (masks.length < 2) {
      continue;
    }

    const moves = masks.length - 1;

    total += moves;
    answer = multiply(answer, piles(masks, sources.length), kModulo);
    answer = multiply(answer, factorials.choose(total, moves), kModulo);
  }

  console.log(answer);
}

main();
