import {
  Factorials,
  multiply,
  power,
  readTriple,
} from "../../../shared/shared.js";

const kModulo = 998244353;
const [players, sum, least] = readTriple();
const factorials = new Factorials(sum + players + 1, kModulo);

function below(total, count, bound) {
  if (count === 0) {
    return total === 0 ? 1 : 0;
  }

  let ways = 0;

  for (let over = 0; over <= count && over * bound <= total; over++) {
    const left = total - over * bound + count - 1;
    const term = multiply(
      factorials.choose(count, over),
      factorials.choose(left, count - 1),
      kModulo,
    );

    ways += over % 2 === 0 ? term : kModulo - term;
  }

  return ways % kModulo;
}

function main() {
  let wins = 0;

  for (let score = least; score <= sum; score++) {
    for (let top = 1; top <= players && top * score <= sum; top++) {
      const ways = below(
        sum - multiply(top, score, kModulo),
        players - top,
        score,
      );
      const teams = factorials.choose(players - 1, top - 1);
      const share = multiply(teams, power(top, kModulo - 2, kModulo), kModulo);

      wins = (wins + multiply(ways, share, kModulo)) % kModulo;
    }
  }

  const all = factorials.choose(sum - least + players - 1, players - 1);

  console.log(multiply(wins, power(all, kModulo - 2, kModulo), kModulo));
}

main();
