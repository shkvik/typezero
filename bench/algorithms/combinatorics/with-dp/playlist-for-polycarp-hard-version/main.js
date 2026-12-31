import { Factorials, multiply, readPair } from "../../../shared/shared.js";

const kModulo = 1000000007;
const [songs, total] = readPair();
const lists = [[], [], []];

for (let song = 0; song < songs; song++) {
  const [time, genre] = readPair();

  lists[genre - 1]?.push(time);
}

const [first = [], second = [], third = []] = lists;
const a = first.length + 1;
const b = second.length + 1;
const c = third.length + 1;
const width = total + 1;
const both = new Array(a * b * width).fill(0);
const alone = new Array(c * width).fill(0);

both[0] = 1;
alone[0] = 1;

function take(cells, time, step, most, inner) {
  for (let row = most - 1; row >= 1; row--) {
    for (let column = 0; column < inner; column++) {
      const from = (row - 1) * step + column * width;
      const to = row * step + column * width;

      for (let sum = total; sum >= time; sum--) {
        const own = cells[to + sum] + cells[from + sum - time];

        cells[to + sum] = own >= kModulo ? own - kModulo : own;
      }
    }
  }
}

for (const time of first) {
  take(both, time, b * width, a, b);
}

for (const time of second) {
  for (let row = 0; row < a; row++) {
    for (let column = b - 1; column >= 1; column--) {
      const to = (row * b + column) * width;

      for (let sum = total; sum >= time; sum--) {
        const own = both[to + sum] + both[to - width + sum - time];

        both[to + sum] = own >= kModulo ? own - kModulo : own;
      }
    }
  }
}

for (const time of third) {
  take(alone, time, width, c, 1);
}

const orders = new Array(a * b * c * 3).fill(0);

for (let x = 0; x < a; x++) {
  for (let y = 0; y < b; y++) {
    for (let z = 0; z < c; z++) {
      const cell = ((x * b + y) * c + z) * 3;
      const counts = [x, y, z];
      const steps = [b * c * 3, c * 3, 3];

      for (let last = 0; last < 3; last++) {
        if (counts[last] === 0) {
          continue;
        }

        const before = cell - steps[last];
        const others =
          orders[before + ((last + 1) % 3)] + orders[before + ((last + 2) % 3)];

        orders[cell + last] = x + y + z === 1 ? 1 : others % kModulo;
      }
    }
  }
}

const factorials = new Factorials(songs, kModulo);

function main() {
  let answer = 0;

  for (let x = 0; x < a; x++) {
    for (let y = 0; y < b; y++) {
      for (let z = 0; z < c; z++) {
        const cell = ((x * b + y) * c + z) * 3;
        const own = orders[cell] + orders[cell + 1] + orders[cell + 2];

        if (own === 0) {
          continue;
        }

        let ways = 0;

        for (let sum = 0; sum <= total; sum++) {
          const pair = both[(x * b + y) * width + sum];

          ways =
            (ways +
              multiply(
                pair,
                alone[multiply(z, width, kModulo) + total - sum],
                kModulo,
              )) %
            kModulo;
        }

        const mixed = multiply(factorials.of(x), factorials.of(y), kModulo);
        const arranged = multiply(mixed, factorials.of(z), kModulo);
        const part = multiply(own % kModulo, arranged, kModulo);

        answer = (answer + multiply(part, ways, kModulo)) % kModulo;
      }
    }
  }

  console.log(answer);
}

main();
