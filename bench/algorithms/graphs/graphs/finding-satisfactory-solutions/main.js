import {
  Factorials,
  multiply,
  power,
  readInt,
  readInts,
} from "../../../shared/shared.js";

const kModulo = 1000000007;
const agents = readInt();
const items = readInts();
const factorials = new Factorials(agents, kModulo);
const lengths = new Map();
const visited = new Set();

for (let agent = 0; agent < agents; agent++) {
  let length = 0;

  for (let own = agent; !visited.has(own); own = items[own] - 1) {
    visited.add(own);
    length++;
  }

  if (length > 0) {
    lengths.set(length, (lengths.get(length) ?? 0) + 1);
  }
}

const kinds = [...lengths];
const states = kinds.reduce((product, kind) => product * (kind[1] + 1), 1);

function countsOf(state) {
  const counts = [];
  let rest = state;

  for (const kind of kinds) {
    const base = Math.max(0, kind[1]) + 1;

    counts.push(rest % base);
    rest = Math.trunc(rest / base);
  }

  return counts;
}

const weights = [];

for (let near = 0; near <= agents; near++) {
  let sum = 0;

  for (let better = 0; better <= Math.min(near, agents - 1); better++) {
    const orders = multiply(
      factorials.of(better),
      factorials.of(agents - 1 - better),
      kModulo,
    );

    sum =
      (sum + multiply(factorials.choose(near, better), orders, kModulo)) %
      kModulo;
  }

  weights.push(sum);
}

const all = [];
const ways = [1];

for (let state = 0; state < states; state++) {
  all.push(countsOf(state));
}

for (let state = 1; state < states; state++) {
  const own = all[state] ?? [];
  let sum = 0;

  for (let part = 1; part <= state; part++) {
    const taken = all[part] ?? [];

    if (!taken.every((count, index) => count <= own[index])) {
      continue;
    }

    let chosen = 1;
    let cycles = 0;
    let size = 0;
    let rest = 0;

    for (const [index, count] of taken.entries()) {
      const length = kinds[index]?.[0] ?? 0;

      chosen = multiply(chosen, factorials.choose(own[index], count), kModulo);
      cycles += count;
      size += count * length;
      rest += (own[index] - count) * length;
    }

    const free = power(weights[rest], size, kModulo);
    const term = multiply(
      multiply(chosen, free, kModulo),
      ways[state - part],
      kModulo,
    );

    sum += cycles % 2 === 1 ? term : kModulo - term;
  }

  ways.push(sum % kModulo);
}

console.log(ways[states - 1]);
