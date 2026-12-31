import { readTriple } from "../../shared/shared.js";

function readFighter() {
  const [health, attack, defence] = readTriple();

  return { health, attack, defence };
}

function cheapest(yang, monster, price) {
  let best = 1000000000;

  for (let attack = yang.attack; attack <= 200; attack++) {
    const hit = attack - monster.defence;
    if (hit <= 0) {
      continue;
    }

    const seconds = Math.trunc((monster.health + hit - 1) / hit);

    for (let defence = yang.defence; defence <= 100; defence++) {
      const lost = Math.max(0, monster.attack - defence) * seconds;
      const health = Math.max(0, lost + 1 - yang.health);
      const cost =
        health * price.health +
        (attack - yang.attack) * price.attack +
        (defence - yang.defence) * price.defence;

      best = Math.min(best, cost);
    }
  }

  return best;
}

const yang = readFighter();
const monster = readFighter();
const price = readFighter();

console.log(cheapest(yang, monster, price));
