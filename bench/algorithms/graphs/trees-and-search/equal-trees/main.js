import { readInt, readInts } from "../../../shared/shared.js";

const count = readInt();

/** The set of the vertices above each one. */
function ancestors(parents) {
  return Array.from({ length: count }, (_, vertex) => {
    let mask = 0n;

    for (let place = vertex; place !== 0; ) {
      place = parents[place - 1] - 1;
      mask |= 1n << BigInt(place);
    }

    return mask;
  });
}

function bitCount(mask) {
  let total = 0;

  for (let left = mask; left !== 0n; left &= left - 1n) {
    total++;
  }

  return total;
}

const first = ancestors(readInts());
const second = ancestors(readInts());
const bits = first.map((_, vertex) => 1n << BigInt(vertex));
/** The vertices that can not stay together with each one. */
const masks = first.map((mask, vertex) => mask ^ second[vertex]);

for (const [vertex, mask] of masks.entries()) {
  for (const [other, bit] of bits.entries()) {
    if ((mask & bit) !== 0n) {
      masks[other] |= bits[vertex];
    }
  }
}

/** The most vertices without a conflict among the allowed ones. */
function largest(allowed) {
  if (allowed === 0n) {
    return 0;
  }

  let worst = 0;
  let worstDegree = 0;

  for (const [vertex, mask] of masks.entries()) {
    if ((allowed & bits[vertex]) === 0n) {
      continue;
    }

    const degree = bitCount(mask & allowed);

    if (degree <= 1) {
      return 1 + largest(allowed & ~(mask | bits[vertex]));
    }

    if (degree > worstDegree) {
      worst = vertex;
      worstDegree = degree;
    }
  }

  const without = allowed & ~bits[worst];

  return Math.max(largest(without), 1 + largest(without & ~masks[worst]));
}

console.log(2 * (count - largest((1n << BigInt(count)) - 1n)));
