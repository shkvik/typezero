import { multiply, readInts } from "../../../shared/shared.js";

function solve(a, b) {
  if (b === 0) {
    return { common: a, factor: 1 };
  }

  let [first, second] = [a, b];
  let [factor, next] = [1, 0];

  while (second !== 0) {
    const share = Math.trunc(first / second);
    const rest = first - share * second;
    const later = factor - share * next;

    first = second;
    second = rest;
    factor = next;
    next = later;
  }

  return { common: first, factor };
}

const input = readInts();
const step = input[0];
const start = input[1];
const otherStep = input[2];
const otherStart = input[3];
const from = Math.max(input[4], start, otherStart);
const to = input[5];

function count() {
  const { common, factor } = solve(step, otherStep);
  const difference = otherStart - start;

  if (common <= 0 || difference % common !== 0) {
    return 0;
  }

  const modulo = Math.max(1, Math.trunc(otherStep / common));
  const shift = ((Math.trunc(difference / common) % modulo) + modulo) % modulo;
  const turned = ((factor % modulo) + modulo) % modulo;
  const whole = step * modulo;
  let first = start + step * multiply(shift, turned, modulo);

  if (whole <= 0) {
    return 0;
  }

  if (first < from) {
    first += Math.trunc((from - first + whole - 1) / whole) * whole;
  }

  return first > to ? 0 : Math.trunc((to - first) / whole) + 1;
}

console.log(count());
