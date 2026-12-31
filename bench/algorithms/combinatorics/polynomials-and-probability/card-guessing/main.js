import {
  Factorials,
  multiply,
  power,
  readPair,
} from "../../../shared/shared.js";

const kModulo = 998244353;

function squared(values) {
  const result = new Array(values.length * 2 - 1).fill(0);

  for (let first = 0; first < values.length; first++) {
    const value = values[first];

    for (let second = 0; second < values.length; second++) {
      const place = first + second;

      if (place >= 0 && place < result.length) {
        result[place] =
          (result[place] + multiply(value, values[second], kModulo)) % kModulo;
      }
    }
  }

  return result;
}

function solve(suit, memory) {
  const factorials = new Factorials(4 * suit, kModulo);
  const smallest = new Array(4 * suit + 1).fill(0);

  for (let least = 1; least <= suit; least++) {
    const choices = [];

    for (let taken = least; taken <= suit; taken++) {
      choices.push(factorials.choose(suit, taken));
    }

    for (const [extra, ways] of squared(squared(choices)).entries()) {
      smallest[4 * least + extra] += ways;
    }
  }

  let total = 0;

  for (let known = 0; known <= Math.min(memory, 4 * suit - 1); known++) {
    const all = factorials.choose(4 * suit, known);
    const inverse = power(all, kModulo - 2, kModulo);
    const expected = multiply(smallest[known] % kModulo, inverse, kModulo);
    const rest = power(4 * suit - known, kModulo - 2, kModulo);
    const chance = multiply(suit - expected + kModulo, rest, kModulo);
    const times = known === memory ? 4 * suit - memory : 1;

    total = (total + multiply(chance, times, kModulo)) % kModulo;
  }

  return total;
}

const [suit, memory] = readPair();

console.log(solve(suit, memory));
