import { multiply, readTriple } from "../../../shared/shared.js";

const kModulo = 1000000007;
const [size, low, high] = readTriple();
const upTo = (limit, rest) => Math.trunc((limit + 3 - rest) / 3);
const counts = [0, 1, 2].map((rest) => upTo(high, rest) - upTo(low - 1, rest));

function arrays() {
  let ways = [1, 0, 0];

  for (let place = 0; place < size; place++) {
    ways = ways.map((_, sum) =>
      counts.reduce(
        (total, count, rest) =>
          (total + multiply(count, ways[(sum + 3 - rest) % 3] ?? 0, kModulo)) %
          kModulo,
        0,
      ),
    );
  }

  return ways[0] ?? 0;
}

console.log(arrays());
