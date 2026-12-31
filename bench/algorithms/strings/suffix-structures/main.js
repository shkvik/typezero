import { readText } from "../../shared/shared.js";

function counts(word) {
  const letters = new Map();

  for (const letter of word) {
    letters.set(letter, (letters.get(letter) ?? 0) + 1);
  }

  return letters;
}

function isPart(word, part) {
  let place = 0;

  for (const letter of word) {
    if (letter === part[place]) {
      place++;
    }
  }

  return place === part.length;
}

function solve(from, to) {
  const have = counts(from);
  const isEnough = [...counts(to)].every(
    ([letter, count]) => (have.get(letter) ?? 0) >= count,
  );

  if (!isEnough) {
    return "need tree";
  }
  if (from.length === to.length) {
    return "array";
  }

  return isPart(from, to) ? "automaton" : "both";
}

const from = readText();
const to = readText();

console.log(solve(from, to));
