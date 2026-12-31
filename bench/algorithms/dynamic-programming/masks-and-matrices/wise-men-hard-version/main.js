import { readInt, readText } from "../../../shared/shared.js";

/** The answers are below 18! and so below the product of these primes, and the products of the rests fit into doubles. */
const PRIMES = [94906249, 94906247];
const men = readInt();
const all = 1 << men;
const knows = Array.from({ length: men }, () =>
  [...readText()].reduce((mask, letter, index) => mask | (Number(letter) << index), 0),
);
const sizes = new Uint8Array(all);

for (let mask = 1; mask < all; mask++) {
  sizes[mask] = sizes[mask & (mask - 1)] + 1;
}

/** For each length of a line and each set of men the lines of men who know their neighbours, inside of the set. */
function groupsOf(prime) {
  const paths = new Float64Array(all * men);
  const groups = Array.from({ length: men + 1 }, () => new Float64Array(all));

  for (let man = 0; man < men; man++) {
    paths[(1 << man) * men + man] = 1;
  }

  for (let mask = 1; mask < all; mask++) {
    let sum = 0;

    for (let last = 0; last < men; last++) {
      const count = paths[mask * men + last] % prime;

      sum += count;

      for (let rest = count === 0 ? 0 : knows[last] & ~mask; rest > 0; rest &= rest - 1) {
        const next = 31 - Math.clz32(rest & -rest);

        paths[(mask | (1 << next)) * men + next] += count;
      }
    }

    groups[sizes[mask]][mask] = sum % prime;
  }

  for (const group of groups) {
    for (let bit = 1; bit < all; bit *= 2) {
      for (let mask = 0; mask < all; mask++) {
        if ((mask & bit) !== 0) {
          group[mask] = (group[mask] + group[mask ^ bit]) % prime;
        }
      }
    }
  }

  return groups;
}

function partsOf(code) {
  const parts = [1];

  for (let place = 0; place < men - 1; place++) {
    if (((code >> place) & 1) === 1) {
      parts[parts.length - 1]++;
    } else {
      parts.push(1);
    }
  }

  return parts.sort((a, b) => a - b).join(" ");
}

function answersFor(prime) {
  const groups = groupsOf(prime);
  const totals = new Map();

  /** Goes over all the ways to split the men into lines, the lengths in order. */
  const split = (parts, product, rest, least) => {
    const last = groups[rest];
    let sum = 0;

    for (let mask = 0; mask < all; mask++) {
      const value = (product[mask] * last[mask]) % prime;

      sum += (men - sizes[mask]) % 2 === 0 ? value : -value;
    }

    totals.set([...parts, rest].join(" "), ((sum % prime) + prime) % prime);

    for (let part = least; 2 * part <= rest; part++) {
      const group = groups[part];

      split(
        [...parts, part],
        product.map((own, mask) => (own * group[mask]) % prime),
        rest - part,
        part,
      );
    }
  };

  split([], new Float64Array(all).fill(1), men, 1);

  // The lines where the neighbours of the ones know each other, the others may too.
  const answers = Array.from({ length: all / 2 }, (_, code) => totals.get(partsOf(code)));

  for (let bit = 1; bit < answers.length; bit *= 2) {
    for (let code = 0; code < answers.length; code++) {
      if ((code & bit) === 0) {
        answers[code] = (answers[code] - answers[code | bit] + prime) % prime;
      }
    }
  }

  return answers;
}

const [first, second] = PRIMES.map((prime) => answersFor(prime));
const [one, other] = PRIMES;
// The primes differ by two, so half of the difference of the rests is the number of whole primes.
const half = (other + 1) / 2;

console.log(
  first
    .map((rest, code) => rest + one * ((((((second[code] - rest) % other) + other) % other) * half) % other))
    .join(" "),
);
