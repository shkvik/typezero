import { maxBig, minBig, readBigTriple } from "../../../shared/shared.js";

const [most, a, b] = readBigTriple();

function common(one, other) {
  return other === 0n ? one : common(other, one % other);
}

const step = maxBig(1n, common(a, b));
const width = minBig(most, a + b);
const seen = new Array(Number(width + 1n)).fill(0n);
function sumTo(last) {
  const blocks = (last + 1n) / step;
  const rest = (last + 1n) % step;

  return (step * blocks * (blocks + 1n)) / 2n + rest * (blocks + 1n);
}

function main() {
  let count = 1n;
  let total = 1n;

  if (0n >= 0 && 0n < seen.length) {
    seen[0n] = 1n;
  }

  for (let limit = 1n; limit <= width; limit++) {
    if (
      limit >= a &&
      (seen[limit - a] ?? 0) === 1n &&
      (seen[limit] ?? 0) === 0n
    ) {
      const stack = [limit];

      if (limit >= 0 && limit < seen.length) {
        seen[limit] = 1n;
      }

      while (BigInt(stack.length) > 0n) {
        const place = stack.pop() ?? 0n;

        count++;

        for (const next of [place - b, place + a]) {
          if (next >= 0n && next <= limit && (seen[next] ?? 0) === 0n) {
            if (next >= 0 && next < seen.length) {
              seen[next] = 1n;
            }
            stack.push(next);
          }
        }
      }
    }

    total += count;
  }

  console.log(String(total + sumTo(most) - sumTo(width)));
}

main();
