import { Series } from "../../../shared/series.js";
import { Factorials, multiply, readPair } from "../../../shared/shared.js";

const MODULO = 998244353;
const LEAF = 32;
const [count, joins] = readPair();
const degree = count - joins - 1;
let size = 1;

while (size <= degree) {
  size *= 2;
}

const series = new Series(2 * size, MODULO);
const factorials = new Factorials(Math.max(count, size), MODULO);
const inverses = [0, 1];

for (let index = 2; index <= size; index++) {
  inverses.push(times(MODULO - Math.floor(MODULO / index), inverses[MODULO % index]));
}

function times(one, other) {
  return multiply(one, other, MODULO);
}

function signed(value, index) {
  return index % 2 === 0 ? value : MODULO - value;
}

function weights() {
  const log = Array.from({ length: size }, (_, index) => signed(inverses[index + 1], index));
  let last = 0;

  return series.power(log, -degree - 1, size).map((value) => {
    last = (value - last + MODULO) % MODULO;

    return last;
  });
}

function stepped(list, place, share) {
  const result = new Array(list.length + 1).fill(0);
  const still = times(place, share);

  for (const [index, value] of list.entries()) {
    result[index] = (result[index] + MODULO - times(value, still)) % MODULO;
    result[index + 1] = (result[index + 1] + MODULO - times(value, share)) % MODULO;
  }

  return result;
}

/** What a block of places does with the numbers that come from the blocks after it. */
function leaf(from, length, weight) {
  let factor = [1];
  let outer = [0];
  let slope = [0];
  let sum = [0];
  const known = [];

  for (let done = 0; done < length; done++) {
    const place = from + length - 1 - done;
    const share = inverses[place + 1];
    const own = weight[degree - place] ?? 0;

    factor = stepped(factor, place, share);
    outer = stepped(outer, place, share);
    slope = stepped(slope, place, share);
    sum = stepped(sum, place, share);
    outer[done + 1] += done + 2;
    slope[done + 1] += 1;
    sum[0] += own;

    for (const [index, value] of known.entries()) {
      sum[index + 1] = (sum[index + 1] + (index + 2) * value) % MODULO;
    }

    known.unshift(own);
  }

  return { factor, outer, slope, sum, known };
}

function joined(first, second, half) {
  const spectrum = (list) => series.spectrum(list, 2 * half);
  const factorSpectrum = spectrum(first.factor);
  const turned = second.known.map((value, index) => (value * index) % MODULO);
  const factor = series.joined(factorSpectrum, spectrum(second.factor));
  const outer = series.joined(factorSpectrum, spectrum(second.outer));
  const slope = series.joined(factorSpectrum, spectrum(second.slope));
  const straight = series.joined(factorSpectrum, spectrum(second.sum));
  const inner = series.joined(spectrum(first.outer), spectrum(second.known));
  const last = series.joined(spectrum(first.slope), spectrum(turned));
  const sum = series.sum(series.sum(straight, inner), last);

  for (const list of [factor, outer, slope, sum]) {
    series.restore(list);
  }

  // The highest coefficient of each product came to the place of the lowest one.
  const top = times(first.factor[half], second.factor[half]);
  const own = {
    factor: [...factor, top],
    outer: [...outer, outer[0]],
    slope: [...slope, slope[0]],
    sum,
    known: [...first.known, ...second.known],
  };

  own.factor[0] = (own.factor[0] - top + MODULO) % MODULO;
  own.outer[0] = 0;
  own.slope[0] = 0;

  for (let index = 1; index <= half; index++) {
    const share = first.slope[index];

    own.outer[index + half] = (own.outer[index + half] + first.outer[index] + half * share) % MODULO;
    own.slope[index + half] = (own.slope[index + half] + share) % MODULO;
  }

  for (let index = 0; index < half; index++) {
    sum[index] = (sum[index] + first.sum[index]) % MODULO;
  }

  return own;
}

function block(from, length, weight) {
  if (length <= LEAF) {
    return leaf(from, length, weight);
  }

  const half = length / 2;

  return joined(block(from, half, weight), block(from + half, half, weight), half);
}

function plain() {
  const parts = block(0, size, weights()).sum;
  const left = [];
  const right = [];
  const shares = [1];

  for (let index = 0; index <= degree; index++) {
    if (index > 0) {
      shares.push(times(shares[index - 1], inverses[index]));
    }

    left.push(times(times(parts[index], factorials.of(degree - index)), factorials.of(degree)));
    right.push(signed(shares[index], index));
  }

  const moved = series.product(left, right, size);

  return shares.map((share, index) => times(moved[degree - index], share));
}

const ways = factorials.choose(count - 1, joins);

console.log([...new Array(joins).fill(0), ...plain().map((value) => times(value, ways))].join(" "));
