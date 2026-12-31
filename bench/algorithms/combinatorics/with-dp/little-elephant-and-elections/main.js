import { readText } from "../../../shared/shared.js";

const kModulo = 1000000007n;
const most = readText();
const counts = new Array(11).fill(0n);

function collect(place, lucky, isLess, rest) {
  if (isLess) {
    let ways = 1n;

    for (let index = 0n; index <= rest; index++) {
      let own = ways;

      for (let left = index; left < rest; left++) {
        own *= 8n;
      }

      if (lucky + index >= 0 && lucky + index < counts.length) {
        counts[lucky + index] += own;
      }
      ways = (ways * 2n * (rest - index)) / (index + 1n);
    }

    return;
  }

  if (place === BigInt(most.length)) {
    if (lucky >= 0 && lucky < counts.length) {
      counts[lucky] += 1n;
    }

    return;
  }

  const limit = BigInt("0123456789".indexOf(most.at(Number(place)) ?? "0"));

  for (let digit = 0n; digit <= limit; digit++) {
    const isLucky = digit === 4n || digit === 7n;

    collect(place + 1n, lucky + (isLucky ? 1n : 0n), digit < limit, rest - 1n);
  }
}

collect(0n, 0n, false, BigInt(most.length));
if (0n >= 0 && 0n < counts.length) {
  counts[0n] += -1n;
}

function assign(party, left) {
  if (party === 6n) {
    return 1n;
  }

  let total = 0n;

  for (let lucky = 0n; lucky <= left; lucky++) {
    const count = counts[lucky] ?? 0;

    if (count > 0n) {
      if (lucky >= 0 && lucky < counts.length) {
        counts[lucky] += -1n;
      }
      total += (count % kModulo) * assign(party + 1n, left - lucky);
      total %= kModulo;
      if (lucky >= 0 && lucky < counts.length) {
        counts[lucky] += 1n;
      }
    }
  }

  return total;
}

function main() {
  let answer = 0n;

  for (let lucky = 1n; lucky <= 10n; lucky++) {
    const own = (counts[lucky] ?? 0) % kModulo;

    if (own > 0n) {
      answer = (answer + own * assign(0n, lucky - 1n)) % kModulo;
    }
  }

  console.log(String(answer));
}

main();
