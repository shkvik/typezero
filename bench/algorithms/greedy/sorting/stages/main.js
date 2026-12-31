import { readPair, readText } from "../../../shared/shared.js";

const [, wanted] = readPair();
const weights = [...readText()]
  .map((letter) => "abcdefghijklmnopqrstuvwxyz".indexOf(letter) + 1)
  .sort((first, second) => first - second);
const rocket = [];

for (const weight of weights) {
  if (rocket.length < wanted && weight - (rocket.at(-1) ?? -1) >= 2) {
    rocket.push(weight);
  }
}

console.log(
  rocket.length === wanted
    ? rocket.reduce((sum, weight) => sum + weight, 0)
    : -1,
);
