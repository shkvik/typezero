import { readPair } from "../../../shared/shared.js";

const kModulo = 1000000009;
const [height, reach] = readPair();
const width = reach + 1;
const cells = width * width * width;

function cell(isOn, a, b, c) {
  return ((isOn * width + a) * width + b) * width + c;
}

function main() {
  let ways = new Array(2 * cells).fill(0);

  ways[cell(1, 0, 0, 0)] = 1;

  for (let bar = 0; bar < height; bar++) {
    const next = new Array(2 * cells).fill(0);

    for (let isOn = 0; isOn <= 1; isOn++) {
      for (let a = 0; a <= reach; a++) {
        for (let b = a; b <= reach; b++) {
          for (let c = b; c <= reach; c++) {
            const count = ways[cell(isOn, a, b, c)] % kModulo;

            if (count === 0) {
              continue;
            }

            const nextA = Math.min(reach, a + 1);
            const nextB = Math.min(reach, b + 1);
            const nextC = Math.min(reach, c + 1);
            const move = (gap, low, high) => {
              const isNear = gap < reach ? 1 : 0;

              if (isOn === 1) {
                next[cell(isNear, 1, low, high)] += count;
              } else {
                next[cell(isNear, low, high, reach)] += count;
              }
            };

            next[cell(isOn, nextA, nextB, nextC)] += count;
            move(a, nextB, nextC);
            move(b, nextA, nextC);
            move(c, nextA, nextB);
          }
        }
      }
    }

    ways = next;
  }

  let total = 0;

  for (const [index, count] of ways.entries()) {
    if (index !== cell(0, reach, reach, reach)) {
      total = (total + count) % kModulo;
    }
  }

  console.log(total);
}

main();
