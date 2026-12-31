import { readTriple } from "../../shared/shared.js";

const [place, points, enough] = readTriple();

function isLucky(score) {
  let value = Math.trunc(score / 50) % 475;

  for (let step = 0; step < 25; step++) {
    value = (value * 96 + 42) % 475;

    if (value + 26 === place) {
      return true;
    }
  }

  return false;
}

function main() {
  let score = points % 50;

  while (score < enough || !isLucky(score)) {
    score += 50;
  }

  console.log(Math.max(0, Math.trunc((score - points + 50) / 100)));
}

main();
