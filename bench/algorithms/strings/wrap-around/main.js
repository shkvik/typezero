import { readInt, readText } from "../../shared/shared.js";

const length = readInt();
const text = readText();

function nextState(state, digit) {
  const seen = text.slice(0, state) + digit;

  for (let size = Math.min(seen.length, text.length); size > 0; size--) {
    if (seen.endsWith(text.slice(0, size))) {
      return size;
    }
  }

  return 0;
}

const steps = Array.from({ length: text.length }, (_, state) => [
  nextState(state, "0"),
  nextState(state, "1"),
]);

function countWithout(start) {
  let ways = new Array(text.length).fill(0);

  if (start >= 0 && start < ways.length) {
    ways[start] += 1;
  }

  for (let place = 0; place < length; place++) {
    const next = new Array(text.length).fill(0);

    for (const [state, targets] of steps.entries()) {
      for (const target of targets) {
        if (target >= 0 && target < next.length) {
          next[target] += ways[state] ?? 0;
        }
      }
    }

    ways = next;
  }

  return ways[start] ?? 0;
}

const without = steps.reduce((sum, _, start) => sum + countWithout(start), 0);

console.log(2 ** length - without);
