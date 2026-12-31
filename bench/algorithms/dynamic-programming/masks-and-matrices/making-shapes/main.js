import { readPair } from "../../../shared/shared.js";

const kModulo = 998244353;
const [count, side] = readPair();
const rights = [0];
const lefts = [0];
const ups = [0];
const downs = [0];

for (let index = 0; index < count; index++) {
  const [x, y] = readPair();

  for (let mask = 0; mask < 1 << index; mask++) {
    rights.push(rights[mask] + Math.max(0, x));
    lefts.push(lefts[mask] + Math.max(0, -x));
    ups.push(ups[mask] + Math.max(0, y));
    downs.push(downs[mask] + Math.max(0, -y));
  }
}

const all = rights.length - 1;
const a = rights[all] + 1;
const b = lefts[all] + 1;
const c = ups[all] + 1;
const d = downs[all] + 1;
const cells = a * b * c * d * 4;

function over(bit, limit, before) {
  return bit === limit ? before : bit > limit ? 1 : 0;
}

function main() {
  let ways = new Array(cells).fill(0);

  ways[0] = 1;

  for (let place = 0; place < 30; place++) {
    const limit = (side >> place) & 1;
    const next = new Array(cells).fill(0);
    let cell = -1;

    for (let right = 0; right < a; right++) {
      for (let left = 0; left < b; left++) {
        for (let up = 0; up < c; up++) {
          for (let down = 0; down < d; down++) {
            for (let flags = 0; flags < 4; flags++) {
              cell++;

              const own = ways[cell] % kModulo;

              if (own === 0) {
                continue;
              }

              for (let mask = 0; mask <= all; mask++) {
                const r = right + rights[mask];
                const l = left + lefts[mask];
                const u = up + ups[mask];
                const w = down + downs[mask];

                if (r % 2 !== l % 2 || u % 2 !== w % 2) {
                  continue;
                }

                const wide = over(r % 2, limit, Math.trunc(flags / 2));
                const high = over(u % 2, limit, flags % 2);
                const goal =
                  (((Math.trunc(r / 2) * b + Math.trunc(l / 2)) * c +
                    Math.trunc(u / 2)) *
                    d +
                    Math.trunc(w / 2)) *
                    4 +
                  wide * 2 +
                  high;

                next[goal] += own;
              }
            }
          }
        }
      }
    }

    ways = next;
  }

  console.log((ways[0] + kModulo - 1) % kModulo);
}

main();
