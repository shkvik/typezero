import {
  Table,
  multiply,
  power,
  readInt,
  readInts,
} from "../../../shared/shared.js";

const kModulo = 1000000007;
const teams = readInt();
const strengths = readInts();
const all = 1 << teams;
const wins = new Table(teams, all, 1);

for (let team = 0; team < teams; team++) {
  const own = strengths[team];

  for (let mask = 1; mask < all; mask++) {
    let last = 0;

    while (((mask >> last) & 1) === 0) {
      last++;
    }

    const under = power(own + strengths[last], kModulo - 2, kModulo);
    const chance =
      mask === 1 << last
        ? multiply(own, under, kModulo)
        : multiply(
            wins.get(team, 1 << last),
            wins.get(team, mask ^ (1 << last)),
            kModulo,
          );

    wins.set(team, mask, chance);
  }
}

function beats(winners, losers) {
  let chance = 1;

  for (let team = 0; team < teams; team++) {
    if (((winners >> team) & 1) === 1) {
      chance = multiply(chance, wins.get(team, losers), kModulo);
    }
  }

  return chance;
}

const strong = new Array(all).fill(0);

function main() {
  let expected = 0;

  for (let mask = 1; mask < all; mask++) {
    let weak = 0;
    let size = 0;

    for (let part = (mask - 1) & mask; part > 0; part = (part - 1) & mask) {
      weak =
        (weak + multiply(strong[part], beats(part, mask ^ part), kModulo)) %
        kModulo;
    }

    for (let rest = mask; rest > 0; rest = Math.trunc(rest / 2)) {
      size += rest % 2;
    }

    strong[mask] = (kModulo + 1 - weak) % kModulo;

    const others = beats(mask, (all - 1) ^ mask);
    const chance = multiply(strong[mask], others, kModulo);

    expected = (expected + multiply(chance, size, kModulo)) % kModulo;
  }

  console.log(expected);
}

main();
