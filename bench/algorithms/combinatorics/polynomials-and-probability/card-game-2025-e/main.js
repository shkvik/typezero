import { multiply, readPair } from "../../../shared/shared.js";

const kModulo = 998244353;
const [suits, ranks] = readPair();

function main() {
  let paths = new Array(ranks + 2).fill(0);

  paths[0] = 1;

  for (let card = 0; card < ranks; card++) {
    const next = new Array(ranks + 2).fill(0);

    for (let extra = 0; extra <= ranks; extra++) {
      const before = extra > 0 ? paths[extra - 1] : 0;

      next[extra] = (before + paths[extra + 1]) % kModulo;
    }

    paths = next;
  }

  let ways = new Array(ranks + 1).fill(0);

  ways[0] = 1;

  for (let suit = 1; suit < suits; suit++) {
    const next = new Array(ranks + 1).fill(0);

    for (let extra = 0; extra <= ranks; extra++) {
      let sum = 0;

      for (let own = 0; own <= extra; own++) {
        sum =
          (sum + multiply(ways[extra - own], paths[own], kModulo)) % kModulo;
      }

      next[extra] = sum;
    }

    ways = next;
  }

  let total = 0;

  for (const [extra, count] of ways.entries()) {
    total = (total + multiply(count, paths[extra], kModulo)) % kModulo;
  }

  console.log(total);
}

main();
