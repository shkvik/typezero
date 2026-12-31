import { Series } from "../../../shared/series.js";
import { Factorials, multiply, power, readPair, readText } from "../../../shared/shared.js";

const MODULO = 998244353;
const [size, limit] = readPair();
/** The signs between the neighbours, from the first place on. */
const signs = ` ${readText()}`;
const factorials = new Factorials(size + 1, MODULO);
const shares = [1];

for (let index = 1; index <= size + 1; index++) {
  shares.push(times(shares[index - 1], inverseOf(index)));
}

function times(one, other) {
  return multiply(one, other, MODULO);
}

function inverseOf(value) {
  return power(value, MODULO - 2, MODULO);
}

function isFree(place, sign) {
  return place < 1 || place > limit || signs[place] === sign;
}

/** The orders of a part that begins at a place and has only one top, by the length. */
function hills(from) {
  let peak = from;

  while (peak <= limit && signs[peak] === "<") {
    peak++;
  }

  let end = peak;

  while (end <= limit && signs[end] === ">") {
    end++;
  }

  const rise = peak - from;
  const counts = [1];
  let sum = 1;

  for (let place = from; place <= size; place++) {
    const steps = place - from;

    if (steps <= rise) {
      counts.push(1);
    } else if (peak > limit) {
      sum = (2 * sum + factorials.choose(steps - 1, rise - 1)) % MODULO;
      counts.push(sum);
    } else {
      counts.push(Math.min(place - 1, limit) >= end ? 0 : factorials.choose(steps, rise));
    }
  }

  return counts;
}

function permutations() {
  let whole = 1;

  while (whole < size + 2) {
    whole *= 2;
  }

  const series = new Series(2 * whole, MODULO);
  const both = [0, 1];
  let two = 1;

  for (let index = 1; index < size; index++) {
    both.push(times(two, shares[index + 1]));
    two = (two * 2) % MODULO;
  }

  const single = series.exponent(both, whole);
  const least = limit + 1;
  const inner = Array.from({ length: least + 1 }, (_, place) => hills(place + 1));
  const weight = (place, length) => times(inner[place][length], shares[length]);
  const known = new Array(least + 1).fill(0);

  known[0] = 1;

  for (let last = 1; last <= Math.min(least, size); last++) {
    let sum = 0;

    for (let place = 1; place <= last; place++) {
      if (isFree(place - 1, ">") && (place === last || isFree(place, "<"))) {
        sum = (sum + times(known[place - 1], weight(place, last - place))) % MODULO;
      }
    }

    known[last] = times(sum, inverseOf(last));
  }

  const later = new Array(size + 1).fill(0);

  later[limit] = times(known[least], least);

  for (let place = 1; place <= least; place++) {
    if (!isFree(place - 1, ">") || !isFree(place, "<")) {
      continue;
    }

    for (let last = least + 1; last <= size; last++) {
      later[last - 1] = (later[last - 1] + times(known[place - 1], weight(place, last - place))) % MODULO;
    }
  }

  const ratio = series.product(later, series.inverse(single, whole), whole);
  const grown = [0];

  for (let index = 1; index <= size; index++) {
    grown.push(times(ratio[index - 1], inverseOf(index)));
  }

  const left = series.product(single, grown, whole);
  const right = new Array(size + 1).fill(0);

  left.set(known.slice(0, least));

  for (let place = limit; place <= size; place++) {
    right[place] = single[size - place];
  }

  for (let place = limit - 1; place >= 1; place--) {
    let sum = 0;

    for (let next = place + 1; next <= size; next++) {
      if ((next === place + 1 || isFree(next - 1, ">")) && isFree(next, "<")) {
        sum = (sum + times(weight(place, next - place - 1), right[next])) % MODULO;
      }
    }

    right[place] = times(sum, inverseOf(size - place));
  }

  let total = 0;

  for (let place = 1; place <= size; place++) {
    if (isFree(place - 1, ">") && (place === size || isFree(place, "<"))) {
      total = (total + times(left[place - 1], right[place])) % MODULO;
    }
  }

  return times(total, factorials.of(size - 1));
}

console.log(permutations());
