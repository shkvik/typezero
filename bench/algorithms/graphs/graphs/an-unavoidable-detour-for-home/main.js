import {
  Factorials,
  Table,
  multiply,
  readInt,
  readInts,
} from "../../../shared/shared.js";

const kModulo = 1000000007;
const towns = readInt();
const degrees = readInts();
const factorials = new Factorials(towns, kModulo);
const known = new Map();
const half = Math.trunc((kModulo + 1) / 2);

function layer(news, ones, twos) {
  if (news < 0 || ones < 0 || twos < 0) {
    return 0;
  }

  if (news === 0 && ones === 0 && twos === 0) {
    return 1;
  }

  const code = (news * 128 + ones) * 128 + twos;
  const ready = known.get(code);

  if (ready !== undefined) {
    return ready;
  }

  let ways = 0;

  if (news > 0) {
    ways =
      ones * layer(news - 1, ones - 1, twos) +
      (twos > 0 ? twos * layer(news - 1, ones + 1, twos - 1) : 0);
  } else if (ones > 0) {
    for (let inner = 0; inner <= twos && ones > 1; inner++) {
      const chosen = factorials.arrange(twos, inner);
      const rest = layer(0, ones - 2, twos - inner);

      ways =
        (ways + multiply(multiply(chosen, rest, kModulo), ones - 1, kModulo)) %
        kModulo;
    }
  } else {
    for (let others = 2; others < twos; others++) {
      const chosen = multiply(
        factorials.arrange(twos - 1, others),
        half,
        kModulo,
      );

      ways =
        (ways + multiply(chosen, layer(0, 0, twos - 1 - others), kModulo)) %
        kModulo;
    }
  }

  ways %= kModulo;
  known.set(code, ways);

  return ways;
}

const sums = [0];

for (const [index, degree] of degrees.entries()) {
  sums.push(sums[index] + degree - 2);
}

const ways = new Table(towns + 1, towns + 1, 0);
const first = degrees[0];

if (first < towns) {
  ways.set(first + 1, first, 1);
}

function main() {
  let answer = 0;

  for (let done = first + 1; done <= towns; done++) {
    for (let last = 1; last < done; last++) {
      const count = ways.get(done, last);

      if (count === 0) {
        continue;
      }

      const twos = sums[done] - sums[done - last];

      if (done === towns) {
        answer =
          (answer + multiply(count, layer(0, last - twos, twos), kModulo)) %
          kModulo;
      }

      for (let news = 1; done + news <= towns; news++) {
        const own = multiply(count, layer(news, last - twos, twos), kModulo);

        ways.set(
          done + news,
          news,
          (ways.get(done + news, news) + own) % kModulo,
        );
      }
    }
  }

  console.log(answer);
}

main();
