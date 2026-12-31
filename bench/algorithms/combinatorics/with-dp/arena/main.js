import {
  Factorials,
  Table,
  multiply,
  power,
  readPair,
} from "../../../shared/shared.js";

const kModulo = 998244353;
const [heroes, health] = readPair();
const factorials = new Factorials(heroes, kModulo);
const ways = new Table(heroes + 1, health + 1, 0);

for (let most = 0; most <= health; most++) {
  ways.set(0, most, 1);
}

for (let alive = 2; alive <= heroes; alive++) {
  const hits = alive - 1;
  const deaths = [];

  for (let left = 0; left <= alive; left++) {
    const chosen = factorials.choose(alive, left);

    deaths.push(multiply(chosen, power(hits, alive - left, kModulo), kModulo));
  }

  for (let most = 1; most <= health; most++) {
    if (most <= hits) {
      ways.set(alive, most, power(most, alive, kModulo));
      continue;
    }

    let sum = 0;

    for (let left = 0; left <= alive; left++) {
      sum =
        (sum + multiply(deaths[left], ways.get(left, most - hits), kModulo)) %
        kModulo;
    }

    ways.set(alive, most, sum);
  }
}

console.log(ways.get(heroes, health));
