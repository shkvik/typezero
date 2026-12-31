import { multiply, readText } from "../../../shared/shared.js";

const kModulo = 998244353;
const text = readText();
const digits = [...text].map((digit) => "0123456789".indexOf(digit)).reverse();

function common(a, b) {
  return b === 0 ? a : common(b, a % b);
}

function fractions(x, y) {
  const scales = Math.trunc(9 / Math.max(1, y));
  const masks = 1 << scales;
  const marks = (factor) =>
    digits
      .slice(0, 0)
      .concat([0, 1, 2, 3, 4, 5, 6, 7, 8, 9])
      .map((digit) => {
        let mask = 0;

        for (let scale = 1; scale <= scales; scale++) {
          if (digit === factor * scale) {
            mask |= 1 << (scale - 1);
          }
        }

        return mask;
      });
  const marksX = marks(x);
  const marksY = marks(y);
  const cells = x * y * masks * masks * 2;
  let ways = new Array(cells).fill(0);

  ways[0] = 1;

  for (const limit of digits) {
    const next = new Array(cells).fill(0);
    let cell = -1;

    for (let carryX = 0; carryX < x; carryX++) {
      for (let carryY = 0; carryY < y; carryY++) {
        for (let maskX = 0; maskX < masks; maskX++) {
          for (let maskY = 0; maskY < masks; maskY++) {
            for (let isOver = 0; isOver < 2; isOver++) {
              cell++;

              const count = ways[cell] % kModulo;

              if (count === 0) {
                continue;
              }

              for (let digit = 0; digit < 10; digit++) {
                const ownX = carryX + digit * x;
                const ownY = carryY + digit * y;
                const lastY = ownY % 10;
                const nextX = maskX | marksX[ownX % 10];
                const nextY = maskY | marksY[lastY];
                const over = lastY === limit ? isOver : lastY > limit ? 1 : 0;
                const place =
                  (((Math.trunc(ownX / 10) * y + Math.trunc(ownY / 10)) *
                    masks +
                    nextX) *
                    masks +
                    nextY) *
                    2 +
                  over;

                next[place] += count;
              }
            }
          }
        }
      }
    }

    ways = next;
  }

  let total = 0;

  for (let maskX = 0; maskX < masks; maskX++) {
    for (let maskY = 0; maskY < masks; maskY++) {
      if ((maskX & maskY) !== 0) {
        total += ways[(multiply(maskX, masks, kModulo) + maskY) * 2] % kModulo;
      }
    }
  }

  return total % kModulo;
}

function main() {
  let total = 0;

  for (const digit of digits.slice().reverse()) {
    total = (total * 10 + digit) % kModulo;
  }

  for (let y = 2; y <= 9; y++) {
    for (let x = 1; x < y; x++) {
      if (common(x, y) === 1) {
        total = (total + 2 * fractions(x, y)) % kModulo;
      }
    }
  }

  console.log(total);
}

main();
