import { Table, multiply, readPair } from "../../../shared/shared.js";

const kModulo = 1_000_000_007;
const kMasks = 16;
const kLayer = 12;
const [levels, moves] = readPair();

function crossed(ways, choices) {
  const result = new Table(kMasks, kLayer + 1, 0);

  for (let mask = 0; mask < kMasks; mask++) {
    for (let count = 0; count <= kLayer; count++) {
      const own = ways.get(mask, count);

      if (own === 0) {
        continue;
      }

      for (const choice of choices) {
        if (count + choice.moves <= kLayer) {
          result.add(mask | choice.mask, count + choice.moves, own);
        }
      }
    }
  }

  return result;
}

function ring() {
  let ways = new Table(kMasks, kLayer + 1, 0);

  ways.set(0, 0, 1);

  for (let side = 0; side < 4; side++) {
    const own = 1 << side;
    const next = 1 << ((side + 1) % 4);
    const both = own | next;

    ways = crossed(ways, [
      { mask: 0, moves: 0 },
      { mask: own, moves: 1 },
    ]);
    ways = crossed(ways, [
      { mask: 0, moves: 0 },
      { mask: own, moves: 1 },
      { mask: next, moves: 1 },
      { mask: both, moves: 1 },
      { mask: both, moves: 2 },
    ]);
  }

  return ways;
}

function covers() {
  const shapes = [1, 2, 4, 8, 3, 6, 12, 9];
  const result = new Table(kMasks, kLayer + 1, 0);

  for (let chosen = 0; chosen < 256; chosen++) {
    let mask = 0;
    let count = 0;
    let right = true;

    for (const [index, shape] of shapes.entries()) {
      if ((chosen & (1 << index)) !== 0) {
        right = right && (mask & shape) === 0;
        mask |= shape;
        count++;
      }
    }

    if (right) {
      result.add(mask, count, 1);
    }
  }

  return result;
}

function grown(states, ways, apart) {
  const result = new Table(kMasks, moves + 1, 0);

  for (let mask = 0; mask < kMasks; mask++) {
    for (let count = 0; count <= moves; count++) {
      const own = states.get(mask, count);

      if (own === 0) {
        continue;
      }

      for (let extra = 0; extra < kMasks; extra++) {
        if (apart && (mask & extra) !== 0) {
          continue;
        }

        for (let more = 0; more <= Math.min(kLayer, moves - count); more++) {
          const factor = ways.get(extra, more);

          if (factor !== 0) {
            const next = mask | extra;
            const sum =
              result.get(next, count + more) + multiply(own, factor, kModulo);

            result.set(next, count + more, sum % kModulo);
          }
        }
      }
    }
  }

  return result;
}

const start = new Table(kMasks, moves + 1, 0);

start.set(0, 0, 1);

const rings = ring();
const cover = covers();

function main() {
  let states = grown(start, cover, true);

  for (let level = 0; level < levels; level++) {
    states = grown(grown(states, rings, false), cover, true);
  }

  let answer = 0;

  for (let mask = 0; mask < kMasks; mask++) {
    answer += states.get(mask, moves);
  }

  for (let factor = 1; factor <= moves; factor++) {
    answer = (answer % kModulo) * factor;
  }

  console.log(answer % kModulo);
}

main();
